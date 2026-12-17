// Assisted-by: Antigravity:gemini-4-neon (2026-12-17)
import { PrismaClient, UserRole } from '@prisma/client';
import * as bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  const adminPassword = await bcrypt.hash('bambang123', 10);
  const employeePassword = await bcrypt.hash('tomo123', 10);

  await prisma.user.upsert({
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

  await prisma.user.upsert({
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

  console.log('Seed selesai: akun admin (bambang) dan pegawai (tomo) siap.');
}

main()
  .catch((err) => {
    console.error(err);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
