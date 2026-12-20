import { INestApplication, ValidationPipe } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Test, TestingModule } from '@nestjs/testing';
import {
  HarvestConfirmationStatus,
  HarvestType,
  NotificationType,
  OrderStatus,
  PeriodStatus,
  PondHealthStatus,
  PondOperationalStatus,
  UserRole,
} from '@prisma/client';
import * as request from 'supertest';
import { AppModule } from '../src/app.module';
import { GlobalHttpExceptionFilter } from '../src/common/filters/http-exception.filter';
import { NotificationsGateway } from '../src/notifications/notifications.gateway';
import { PrismaService } from '../src/prisma/prisma.service';

describe('LeleQu Employee Backend HTTP API (e2e)', () => {
  let app: INestApplication;
  let jwtService: JwtService;
  let employeeToken: string;
  let managerToken: string;
  let prismaMock: any;
  let gatewayMock: any;

  const pondA1 = {
    id: 'pond-a1',
    code: 'KLM-A1',
    name: 'Kolam A1',
    type: 'Terpal',
    location: 'Blok A',
    maxCapacityKg: 350,
    operationalStatus: PondOperationalStatus.AKTIF,
    healthStatus: PondHealthStatus.NORMAL,
  };

  const activePeriod = {
    id: 'period-a1',
    pondId: 'pond-a1',
    periodNumber: 1,
    status: PeriodStatus.PEMBESARAN,
    startDate: new Date('2026-10-01'),
    endDate: null,
    initialSeedCount: 2500,
    estimatedFishCount: 2400,
    estimatedWeightKg: 300,
    totalHarvestedWeightKg: 20,
  };

  beforeAll(async () => {
    prismaMock = {
      $connect: jest.fn(),
      $disconnect: jest.fn(),
      $transaction: jest.fn((cb: (tx: any) => Promise<any>) => cb(prismaMock)),
      user: {
        findUnique: jest.fn(),
        findMany: jest.fn(),
      },
      pond: {
        findUnique: jest.fn(),
        findMany: jest.fn(),
        update: jest.fn(),
      },
      pondAssignment: {
        findUnique: jest.fn(),
        findMany: jest.fn(),
      },
      cultivationPeriod: {
        findUnique: jest.fn(),
        findFirst: jest.fn(),
        update: jest.fn(),
      },
      harvest: {
        create: jest.fn(),
        findFirst: jest.fn(),
        findMany: jest.fn(),
        findUnique: jest.fn(),
        findUniqueOrThrow: jest.fn(),
        count: jest.fn(),
        aggregate: jest.fn(),
        update: jest.fn(),
      },
      order: {
        create: jest.fn(),
        findMany: jest.fn(),
        findUnique: jest.fn(),
        findUniqueOrThrow: jest.fn(),
        count: jest.fn(),
        update: jest.fn(),
      },
      orderStatusHistory: {
        create: jest.fn(),
        findMany: jest.fn(),
      },
      monitoringLog: {
        findMany: jest.fn(),
      },
      stockMutation: {
        findFirst: jest.fn(),
        create: jest.fn(),
      },
      notification: {
        create: jest.fn(),
        findMany: jest.fn(),
        findUnique: jest.fn(),
        count: jest.fn(),
        update: jest.fn(),
        updateMany: jest.fn(),
      },
    };

    gatewayMock = {
      emitNewOrderNotification: jest.fn(),
      emitUserNotification: jest.fn(),
    };

    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(PrismaService)
      .useValue(prismaMock)
      .overrideProvider(NotificationsGateway)
      .useValue(gatewayMock)
      .compile();

    app = moduleFixture.createNestApplication();
    app.useGlobalPipes(
      new ValidationPipe({
        whitelist: true,
        forbidNonWhitelisted: true,
        transform: true,
      }),
    );
    app.useGlobalFilters(new GlobalHttpExceptionFilter());
    await app.init();

    jwtService = moduleFixture.get(JwtService);
    employeeToken = jwtService.sign({
      sub: 'emp-1',
      username: 'tomo',
      role: UserRole.EMPLOYEE,
    });
    managerToken = jwtService.sign({
      sub: 'mgr-1',
      username: 'manager',
      role: UserRole.MANAGER,
    });
  });

  beforeEach(() => {
    jest.clearAllMocks();
    prismaMock.$transaction.mockImplementation((cb: (tx: any) => Promise<any>) =>
      cb(prismaMock),
    );
  });

  afterAll(async () => {
    await app.close();
  });

  describe('Authentication & Authorization', () => {
    it('mengembalikan 401 jika mengakses endpoint tanpa token JWT', async () => {
      await request(app.getHttpServer()).get('/employee-dashboard').expect(401);
      await request(app.getHttpServer()).get('/orders').expect(401);
      await request(app.getHttpServer()).get('/notifications').expect(401);
    });

    it('mengembalikan 403 jika EMPLOYEE mencoba memproses pengajuan panen seluruhnya', async () => {
      await request(app.getHttpServer())
        .patch('/harvest/request/req-1/process')
        .set('Authorization', `Bearer ${employeeToken}`)
        .send({ action: 'APPROVE' })
        .expect(403);
    });

    it('mengembalikan 403 jika EMPLOYEE mencoba membuat pesanan baru', async () => {
      await request(app.getHttpServer())
        .post('/orders')
        .set('Authorization', `Bearer ${employeeToken}`)
        .send({
          customerName: 'Pak Andi',
          customerPhone: '08123456789',
          weightKg: 10,
          pricePerKg: 25000,
        })
        .expect(403);
    });
  });

  describe('Harvest HTTP Endpoints & DTO Validation', () => {
    it('mengembalikan 400 jika berat panen <= 0 atau mengirim employeeId liar di body', async () => {
      await request(app.getHttpServer())
        .post('/harvest')
        .set('Authorization', `Bearer ${employeeToken}`)
        .send({ pondId: 'pond-a1', weightKg: 0 })
        .expect(400);

      await request(app.getHttpServer())
        .post('/harvest')
        .set('Authorization', `Bearer ${employeeToken}`)
        .send({ pondId: 'pond-a1', weightKg: 15, employeeId: 'spoofed-id' })
        .expect(400);
    });

    it('POST /harvest mencatat panen sebagian dengan status 201', async () => {
      prismaMock.pond.findUnique.mockResolvedValue(pondA1);
      prismaMock.pondAssignment.findUnique.mockResolvedValue({
        userId: 'emp-1',
        pondId: 'pond-a1',
      });
      prismaMock.cultivationPeriod.findFirst.mockResolvedValue(activePeriod);
      const saved = {
        id: 'harv-1',
        pondId: 'pond-a1',
        periodId: 'period-a1',
        officerId: 'emp-1',
        harvestType: HarvestType.PARTIAL,
        weightKg: 35,
        fishCount: 280,
        confirmationStatus: HarvestConfirmationStatus.CONFIRMED,
        pond: pondA1,
        period: activePeriod,
        officer: { id: 'emp-1', username: 'tomo', fullName: 'Tomo', role: UserRole.EMPLOYEE },
        confirmedBy: { id: 'emp-1', username: 'tomo', fullName: 'Tomo', role: UserRole.EMPLOYEE },
      };
      prismaMock.harvest.create.mockResolvedValue(saved);
      prismaMock.harvest.findUniqueOrThrow.mockResolvedValue(saved);

      const res = await request(app.getHttpServer())
        .post('/harvest')
        .set('Authorization', `Bearer ${employeeToken}`)
        .send({ pondId: 'pond-a1', weightKg: 35, fishCount: 280 })
        .expect(201);

      expect(res.body.data.weightKg).toBe(35);
      expect(res.body.data.officerId).toBe('emp-1');
    });

    it('POST /harvest/request membuat pengajuan panen seluruhnya dan GET /harvest/request mengembalikannya', async () => {
      prismaMock.pond.findUnique.mockResolvedValue(pondA1);
      prismaMock.pondAssignment.findUnique.mockResolvedValue({
        userId: 'emp-1',
        pondId: 'pond-a1',
      });
      prismaMock.cultivationPeriod.findFirst.mockResolvedValue(activePeriod);
      prismaMock.harvest.findFirst.mockResolvedValue(null);
      prismaMock.user.findMany.mockResolvedValue([{ id: 'mgr-1' }]);
      prismaMock.notification.create.mockResolvedValue({
        id: 'n-1',
        userId: 'mgr-1',
        title: 'Pengajuan Panen Seluruhnya',
        message: 'Tomo mengajukan panen seluruhnya',
        createdAt: new Date(),
      });

      const pending = {
        id: 'req-1',
        pondId: 'pond-a1',
        periodId: 'period-a1',
        officerId: 'emp-1',
        harvestType: HarvestType.FULL,
        weightKg: 250,
        fishCount: 2000,
        confirmationStatus: HarvestConfirmationStatus.PENDING_CONFIRMATION,
        pond: pondA1,
        period: activePeriod,
        officer: { id: 'emp-1', username: 'tomo', fullName: 'Tomo', role: UserRole.EMPLOYEE },
        confirmedBy: null,
      };
      prismaMock.harvest.create.mockResolvedValue(pending);

      const createRes = await request(app.getHttpServer())
        .post('/harvest/request')
        .set('Authorization', `Bearer ${employeeToken}`)
        .send({ pondId: 'pond-a1', weightKg: 250, fishCount: 2000 })
        .expect(201);

      expect(createRes.body.periodClosed).toBe(false);
      expect(createRes.body.data.confirmationStatus).toBe('PENDING_CONFIRMATION');

      prismaMock.pondAssignment.findMany.mockResolvedValue([{ pondId: 'pond-a1' }]);
      prismaMock.harvest.findMany.mockResolvedValue([pending]);
      prismaMock.harvest.count.mockResolvedValue(1);

      const listRes = await request(app.getHttpServer())
        .get('/harvest/request')
        .set('Authorization', `Bearer ${employeeToken}`)
        .expect(200);

      expect(listRes.body.data).toHaveLength(1);
      expect(listRes.body.data[0].id).toBe('req-1');
    });

    it('GET /harvest/:id mengembalikan 404 saat data tidak ada', async () => {
      prismaMock.harvest.findUnique.mockResolvedValue(null);

      await request(app.getHttpServer())
        .get('/harvest/non-existent')
        .set('Authorization', `Bearer ${employeeToken}`)
        .expect(404);
    });
  });

  describe('Orders & Real-Time Notifications HTTP Flow', () => {
    it('POST /orders oleh Manager membuat pesanan dan mengirim notifikasi ke pegawai', async () => {
      const createdOrder = {
        id: 'ord-100',
        orderNumber: 'ORD-261220-8888',
        customerName: 'Catering Sedap',
        customerPhone: '0811111111',
        weightKg: 30,
        totalAmount: 750000,
        status: OrderStatus.MENUNGGU,
        assignedEmployeeId: null,
        items: [],
        statusHistories: [],
      };
      prismaMock.order.create.mockResolvedValue(createdOrder);
      prismaMock.user.findMany.mockResolvedValue([{ id: 'emp-1' }]);
      prismaMock.notification.create.mockResolvedValue({
        id: 'notif-100',
        userId: 'emp-1',
        type: NotificationType.NEW_ORDER,
        title: 'Pesanan Baru Masuk',
        message: 'Pesanan ORD-261220-8888 masuk',
        orderId: 'ord-100',
        orderNumber: 'ORD-261220-8888',
        isRead: false,
        createdAt: new Date(),
      });

      const res = await request(app.getHttpServer())
        .post('/orders')
        .set('Authorization', `Bearer ${managerToken}`)
        .send({
          customerName: 'Catering Sedap',
          customerPhone: '0811111111',
          weightKg: 30,
          pricePerKg: 25000,
        })
        .expect(201);

      expect(res.body.data.orderNumber).toBe('ORD-261220-8888');
      expect(gatewayMock.emitNewOrderNotification).toHaveBeenCalledTimes(1);
    });

    it('PATCH /orders/:id/status memvalidasi transisi dan menolak status tidak valid (400)', async () => {
      prismaMock.order.findUnique.mockResolvedValue({
        id: 'ord-100',
        orderNumber: 'ORD-261220-8888',
        status: OrderStatus.MENUNGGU,
        assignedEmployeeId: 'emp-1',
      });

      await request(app.getHttpServer())
        .patch('/orders/ord-100/status')
        .set('Authorization', `Bearer ${employeeToken}`)
        .send({ status: 'SELESAI' })
        .expect(400);
    });

    it('PATCH /notifications/read-all dan GET /notifications/unread-count berfungsi dengan benar', async () => {
      prismaMock.notification.count
        .mockResolvedValueOnce(2)
        .mockResolvedValueOnce(1);

      const countRes = await request(app.getHttpServer())
        .get('/notifications/unread-count')
        .set('Authorization', `Bearer ${employeeToken}`)
        .expect(200);

      expect(countRes.body).toEqual({
        unreadCount: 2,
        unreadNewOrderCount: 1,
      });

      prismaMock.notification.updateMany.mockResolvedValue({ count: 2 });

      const readAllRes = await request(app.getHttpServer())
        .patch('/notifications/read-all')
        .set('Authorization', `Bearer ${employeeToken}`)
        .expect(200);

      expect(readAllRes.body.updatedCount).toBe(2);
    });
  });

  describe('Employee Dashboard HTTP Endpoints', () => {
    it('GET /employee-dashboard mengembalikan ringkasan dinamis dan status banner', async () => {
      prismaMock.user.findUnique.mockResolvedValue({
        id: 'emp-1',
        username: 'tomo',
        fullName: 'Tomo Wijaya',
        jobTitle: 'Operator Budidaya',
        role: UserRole.EMPLOYEE,
        isActive: true,
      });
      prismaMock.pondAssignment.findMany.mockResolvedValue([{ pondId: 'pond-a1' }]);
      prismaMock.harvest.aggregate.mockResolvedValue({
        _sum: { weightKg: 80, fishCount: 640 },
      });
      prismaMock.harvest.count
        .mockResolvedValueOnce(2)
        .mockResolvedValueOnce(1);
      prismaMock.order.count
        .mockResolvedValueOnce(1)
        .mockResolvedValueOnce(2)
        .mockResolvedValueOnce(3);
      prismaMock.pond.findMany.mockResolvedValue([
        { ...pondA1, periods: [activePeriod], monitoringLogs: [] },
      ]);
      prismaMock.notification.findMany
        .mockResolvedValueOnce([])
        .mockResolvedValueOnce([]);
      prismaMock.notification.count.mockResolvedValue(0);
      prismaMock.harvest.findMany.mockResolvedValue([]);
      prismaMock.orderStatusHistory.findMany.mockResolvedValue([]);
      prismaMock.monitoringLog.findMany.mockResolvedValue([]);

      const res = await request(app.getHttpServer())
        .get('/employee-dashboard')
        .set('Authorization', `Bearer ${employeeToken}`)
        .expect(200);

      expect(res.body.summary.totalHarvestWeightKg).toBe(80);
      expect(res.body.summary.incomingOrdersCount).toBe(1);
      expect(res.body.summary.processingOrdersCount).toBe(2);
      expect(res.body.summary.completedOrdersCount).toBe(3);
      expect(res.body.summary.pendingHarvestRequestCount).toBe(1);
      expect(res.body.assignedPonds).toHaveLength(1);
    });
  });
});
