import {
  HarvestConfirmationStatus,
  HarvestType,
  NotificationType,
  OrderStatus,
  PaymentMethod,
  PaymentStatus,
  PeriodStatus,
  PondHealthStatus,
  PondOperationalStatus,
  PrismaClient,
  ProductType,
  StockMutationType,
  UserRole,
} from '@prisma/client';
import * as bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  const adminPassword = await bcrypt.hash('bambang123', 10);
  const employeePassword = await bcrypt.hash('tomo123', 10);
  const demoEmployeePassword = await bcrypt.hash('123456', 10);

  const admin = await prisma.user.upsert({
    where: { username: 'bambang' },
    update: {},
    create: {
      username: 'bambang',
      passwordHash: adminPassword,
      fullName: 'Bambang',
      jobTitle: 'Admin LeleQu',
      phone: '+62 811-2200-8811',
      email: 'bambang@lelequ.farm',
      role: UserRole.ADMIN,
    },
  });

  const tomo = await prisma.user.upsert({
    where: { username: 'tomo' },
    update: {},
    create: {
      username: 'tomo',
      passwordHash: employeePassword,
      fullName: 'Tomo',
      jobTitle: 'Operator Budidaya Lapangan',
      phone: '+62 812-3456-7890',
      email: 'tomo@lelequ.id',
      role: UserRole.EMPLOYEE,
    },
  });

  const budi = await prisma.user.upsert({
    where: { username: 'pegawai' },
    update: {},
    create: {
      username: 'pegawai',
      passwordHash: demoEmployeePassword,
      fullName: 'Budi Santoso',
      jobTitle: 'Operator Budidaya Lapangan',
      phone: '+62 812-8830-4421',
      email: 'budi.santoso@leleku.id',
      role: UserRole.EMPLOYEE,
    },
  });

  const pondA1 = await prisma.pond.upsert({
    where: { code: 'KLM-A1' },
    update: {},
    create: {
      code: 'KLM-A1',
      name: 'Kolam A1',
      type: 'Bioflok',
      location: 'Blok A · Sleman',
      maxCapacityKg: 350,
      operationalStatus: PondOperationalStatus.AKTIF,
      healthStatus: PondHealthStatus.NORMAL,
    },
  });

  const pondA2 = await prisma.pond.upsert({
    where: { code: 'KLM-A2' },
    update: {},
    create: {
      code: 'KLM-A2',
      name: 'Kolam A2',
      type: 'Beton',
      location: 'Blok A · Sleman',
      maxCapacityKg: 350,
      operationalStatus: PondOperationalStatus.AKTIF,
      healthStatus: PondHealthStatus.ATTENTION,
    },
  });

  const pondB1 = await prisma.pond.upsert({
    where: { code: 'KLM-B1' },
    update: {},
    create: {
      code: 'KLM-B1',
      name: 'Kolam B1',
      type: 'Bioflok',
      location: 'Blok B · Sleman',
      maxCapacityKg: 420,
      operationalStatus: PondOperationalStatus.AKTIF,
      healthStatus: PondHealthStatus.NORMAL,
    },
  });

  for (const emp of [tomo, budi]) {
    for (const pond of [pondA1, pondA2, pondB1]) {
      await prisma.pondAssignment.upsert({
        where: { userId_pondId: { userId: emp.id, pondId: pond.id } },
        update: {},
        create: { userId: emp.id, pondId: pond.id },
      });
    }
  }

  const existingPeriodA1 = await prisma.cultivationPeriod.findFirst({
    where: { pondId: pondA1.id, periodNumber: 4 },
  });
  const periodA1 =
    existingPeriodA1 ??
    (await prisma.cultivationPeriod.create({
      data: {
        pondId: pondA1.id,
        periodNumber: 4,
        status: PeriodStatus.PEMBESARAN,
        startDate: new Date('2026-10-28T00:00:00Z'),
        seedSource: 'Unit Pembenihan LeleQu Blok A',
        initialSeedCount: 2800,
        estimatedFishCount: 2500,
        estimatedWeightKg: 265,
        totalMortalityCount: 45,
        totalHarvestedWeightKg: 32,
      },
    }));

  const existingPeriodB1 = await prisma.cultivationPeriod.findFirst({
    where: { pondId: pondB1.id, periodNumber: 5 },
  });
  const periodB1 =
    existingPeriodB1 ??
    (await prisma.cultivationPeriod.create({
      data: {
        pondId: pondB1.id,
        periodNumber: 5,
        status: PeriodStatus.PANEN,
        startDate: new Date('2026-09-18T00:00:00Z'),
        seedSource: 'Unit Pembenihan LeleQu Blok B',
        initialSeedCount: 3200,
        estimatedFishCount: 3000,
        estimatedWeightKg: 340,
        totalMortalityCount: 60,
        totalHarvestedWeightKg: 20,
      },
    }));

  const existingHarvestCount = await prisma.harvest.count();
  if (existingHarvestCount === 0) {
    await prisma.harvest.create({
      data: {
        pondId: pondA1.id,
        periodId: periodA1.id,
        officerId: tomo.id,
        harvestType: HarvestType.PARTIAL,
        commodityType: 'Lele Konsumsi (8-9 ekor/kg)',
        fishCount: 255,
        weightKg: 32,
        notes: 'Sortir ikan ukuran terbesar agar pertumbuhan kolam merata.',
        confirmationStatus: HarvestConfirmationStatus.CONFIRMED,
        confirmedById: admin.id,
        confirmedAt: new Date(),
        harvestDate: new Date('2026-12-11T08:00:00Z'),
      },
    });

    await prisma.harvest.create({
      data: {
        pondId: pondB1.id,
        periodId: periodB1.id,
        officerId: tomo.id,
        harvestType: HarvestType.FULL,
        commodityType: 'Lele Konsumsi',
        fishCount: 3000,
        weightKg: 340,
        notes: 'Usia budidaya sudah matang dan ukuran ikan seragam siap panen total.',
        confirmationStatus: HarvestConfirmationStatus.PENDING_CONFIRMATION,
        harvestDate: new Date('2026-12-14T16:40:00Z'),
      },
    });

    await prisma.stockMutation.create({
      data: {
        type: StockMutationType.IN,
        title: 'Panen Sebagian Kolam A1',
        weightKg: 32,
        createdById: tomo.id,
      },
    });
  }

  const order1 = await prisma.order.upsert({
    where: { orderNumber: 'ORD-2612-001' },
    update: {},
    create: {
      orderNumber: 'ORD-2612-001',
      customerName: 'RM Sumber Rejeki',
      customerPhone: '0812-3401-9921',
      customerType: 'Restoran / Warung',
      productType: ProductType.LELE_SEGAR,
      productDetail: 'Isi 8-9 ekor/kg, kirim hidup',
      weightKg: 45,
      pricePerKg: 23500,
      totalAmount: 1057500,
      paymentMethod: PaymentMethod.TRANSFER_BANK,
      paymentStatus: PaymentStatus.UANG_DP,
      dpAmount: 500000,
      status: OrderStatus.MENUNGGU,
      scheduleNote: 'Siapkan sebelum pukul 13.00 WIB',
      createdById: admin.id,
      assignedEmployeeId: tomo.id,
      items: {
        create: [
          {
            productType: ProductType.LELE_SEGAR,
            productName: 'Lele Segar Konsumsi',
            sizeGrade: 'Isi 8-9 ekor/kg',
            quantityKg: 45,
            fishCount: 380,
            unitPrice: 23500,
            subtotal: 1057500,
          },
        ],
      },
      statusHistories: {
        create: [
          {
            previousStatus: null,
            newStatus: OrderStatus.MENUNGGU,
            changedById: admin.id,
            note: 'Pesanan baru masuk ke sistem.',
          },
        ],
      },
    },
  });

  await prisma.order.upsert({
    where: { orderNumber: 'ORD-2612-002' },
    update: {},
    create: {
      orderNumber: 'ORD-2612-002',
      customerName: 'Warung Pecel Lele Mbak Yuni',
      customerPhone: '0812-9012-7741',
      customerType: 'Warung Reguler',
      productType: ProductType.LELE_SEGAR,
      productDetail: 'Isi 8-9 ekor/kg',
      weightKg: 30,
      pricePerKg: 23500,
      totalAmount: 705000,
      paymentMethod: PaymentMethod.COD,
      paymentStatus: PaymentStatus.BELUM_LUNAS,
      status: OrderStatus.DIPROSES,
      scheduleNote: 'Sedang proses penimbangan dan packing',
      createdById: admin.id,
      assignedEmployeeId: tomo.id,
      items: {
        create: [
          {
            productType: ProductType.LELE_SEGAR,
            productName: 'Lele Segar Konsumsi',
            sizeGrade: 'Isi 8-9 ekor/kg',
            quantityKg: 30,
            fishCount: 255,
            unitPrice: 23500,
            subtotal: 705000,
          },
        ],
      },
      statusHistories: {
        create: [
          {
            previousStatus: null,
            newStatus: OrderStatus.MENUNGGU,
            changedById: admin.id,
            note: 'Pesanan baru masuk.',
          },
          {
            previousStatus: OrderStatus.MENUNGGU,
            newStatus: OrderStatus.DIPROSES,
            changedById: tomo.id,
            note: 'Mulai sortir dan penimbangan di kolam.',
          },
        ],
      },
    },
  });

  const existingNotif = await prisma.notification.count();
  if (existingNotif === 0) {
    await prisma.notification.create({
      data: {
        userId: tomo.id,
        type: NotificationType.NEW_ORDER,
        title: 'Pesanan Baru Masuk',
        message: `Pesanan ${order1.orderNumber} dari ${order1.customerName} (${order1.weightKg} kg Lele Segar) menunggu diproses.`,
        isRead: false,
        orderId: order1.id,
        orderNumber: order1.orderNumber,
      },
    });
  }

  console.log(
    'Seed selesai: akun admin (bambang), pegawai (tomo & pegawai), kolam, periode, panen, pesanan, dan notifikasi siap.',
  );
}

main()
  .catch((err) => {
    console.error(err);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
