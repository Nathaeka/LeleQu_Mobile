import { Logger, ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { AppModule } from './app.module';
import { GlobalHttpExceptionFilter } from './common/filters/http-exception.filter';

function resolveCorsOrigin(): boolean | string[] {
  const raw = process.env.CORS_ORIGIN?.trim();
  if (!raw || raw === '*') {
    return true;
  }
  return raw
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);
}

async function bootstrap() {
  const logger = new Logger('Bootstrap');
  const app = await NestFactory.create(AppModule);

  app.enableCors({
    origin: resolveCorsOrigin(),
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
    credentials: true,
  });

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );

  app.useGlobalFilters(new GlobalHttpExceptionFilter());

  const swaggerConfig = new DocumentBuilder()
    .setTitle('LeleQu API — Backend Pegawai & Operasional')
    .setDescription(
      'REST API & WebSocket Backend LeleQu (NestJS + Prisma + PostgreSQL) mencakup modul Auth, Users, Reports, Harvest, Employee Dashboard, Orders, dan Notifications.',
    )
    .setVersion('1.1')
    .addBearerAuth()
    .addTag('Auth', 'Autentikasi JWT dan profil sesi login')
    .addTag('Employee Dashboard', 'Ringkasan dinamis & aktivitas terbaru pegawai')
    .addTag('Harvest', 'Pencatatan panen sebagian dan pengajuan panen seluruhnya')
    .addTag('Orders', 'Daftar pesanan masuk, detail, dan pembaruan status pesanan')
    .addTag('Notifications', 'Notifikasi pesanan baru (REST + Socket.IO)')
    .addTag('Users', 'Manajemen pengguna (Admin/Manager)')
    .addTag('Reports', 'Laporan operasional & pendapatan')
    .build();

  const document = SwaggerModule.createDocument(app, swaggerConfig);
  SwaggerModule.setup('api/docs', app, document, {
    swaggerOptions: {
      persistAuthorization: true,
    },
  });

  const port = Number(process.env.PORT ?? 3000);
  const host = process.env.HOST ?? '0.0.0.0';
  await app.listen(port, host);

  logger.log(`LeleQu Backend berjalan di http://${host}:${port}`);
  logger.log(`Swagger Docs tersedia di http://<IP-LAN-ANDA>:${port}/api/docs`);
  logger.log(`Socket.IO namespace notifikasi aktif di /notifications`);
}

bootstrap();
