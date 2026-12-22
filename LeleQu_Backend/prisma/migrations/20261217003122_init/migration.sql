-- CreateEnum
CREATE TYPE "UserRole" AS ENUM ('ADMIN', 'MANAGER', 'EMPLOYEE');

-- CreateEnum
CREATE TYPE "PondOperationalStatus" AS ENUM ('AKTIF', 'PERSIAPAN', 'PASCA_PANEN');

-- CreateEnum
CREATE TYPE "PondHealthStatus" AS ENUM ('NORMAL', 'ATTENTION');

-- CreateEnum
CREATE TYPE "PeriodStatus" AS ENUM ('PEMBESARAN', 'PANEN', 'SELESAI');

-- CreateEnum
CREATE TYPE "PeriodRequestStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED');

-- CreateEnum
CREATE TYPE "HarvestType" AS ENUM ('PARTIAL', 'FULL');

-- CreateEnum
CREATE TYPE "HarvestConfirmationStatus" AS ENUM ('PENDING_CONFIRMATION', 'CONFIRMED', 'REJECTED');

-- CreateEnum
CREATE TYPE "StockMutationType" AS ENUM ('IN', 'OUT');

-- CreateEnum
CREATE TYPE "ProductType" AS ENUM ('LELE_SEGAR', 'LELE_BEKU', 'NUGGET_LELE', 'ROLADE_LELE');

-- CreateEnum
CREATE TYPE "OrderStatus" AS ENUM ('DIPROSES', 'MENUNGGU', 'SELESAI', 'DIBATALKAN');

-- CreateEnum
CREATE TYPE "PaymentMethod" AS ENUM ('COD', 'CASH', 'TRANSFER_BANK', 'QRIS');

-- CreateEnum
CREATE TYPE "PaymentStatus" AS ENUM ('BELUM_LUNAS', 'UANG_DP', 'LUNAS', 'DIBATALKAN');

-- CreateTable
CREATE TABLE "users" (
    "id" TEXT NOT NULL,
    "username" TEXT NOT NULL,
    "password_hash" TEXT NOT NULL,
    "full_name" TEXT NOT NULL,
    "job_title" TEXT,
    "phone" TEXT,
    "email" TEXT,
    "role" "UserRole" NOT NULL DEFAULT 'EMPLOYEE',
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ponds" (
    "id" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "location" TEXT,
    "max_capacity_kg" DOUBLE PRECISION NOT NULL,
    "operational_status" "PondOperationalStatus" NOT NULL DEFAULT 'AKTIF',
    "health_status" "PondHealthStatus" NOT NULL DEFAULT 'NORMAL',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ponds_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cultivation_periods" (
    "id" TEXT NOT NULL,
    "pond_id" TEXT NOT NULL,
    "period_number" INTEGER NOT NULL,
    "status" "PeriodStatus" NOT NULL DEFAULT 'PEMBESARAN',
    "start_date" TIMESTAMP(3) NOT NULL,
    "end_date" TIMESTAMP(3),
    "seed_source" TEXT,
    "initial_seed_count" INTEGER NOT NULL,
    "estimated_fish_count" INTEGER NOT NULL,
    "estimated_weight_kg" DOUBLE PRECISION NOT NULL,
    "total_mortality_count" INTEGER NOT NULL DEFAULT 0,
    "total_harvested_weight_kg" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "cultivation_periods_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "period_requests" (
    "id" TEXT NOT NULL,
    "pond_id" TEXT NOT NULL,
    "proposed_period_number" INTEGER NOT NULL,
    "seed_count" INTEGER NOT NULL,
    "initial_weight_kg" DOUBLE PRECISION NOT NULL,
    "planned_stocking_date" TIMESTAMP(3) NOT NULL,
    "seed_source" TEXT,
    "notes" TEXT,
    "requested_by" TEXT NOT NULL,
    "status" "PeriodRequestStatus" NOT NULL DEFAULT 'PENDING',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "period_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "monitoring_logs" (
    "id" TEXT NOT NULL,
    "pond_id" TEXT NOT NULL,
    "period_id" TEXT,
    "officer_id" TEXT NOT NULL,
    "water_temp_c" DOUBLE PRECISION NOT NULL,
    "water_ph" DOUBLE PRECISION NOT NULL,
    "water_condition" TEXT NOT NULL,
    "fish_activity" TEXT NOT NULL,
    "fish_appetite" TEXT NOT NULL,
    "mortality_count" INTEGER NOT NULL DEFAULT 0,
    "feed_amount_kg" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "result_status" "PondHealthStatus" NOT NULL DEFAULT 'NORMAL',
    "notes" TEXT,
    "recorded_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "monitoring_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "harvests" (
    "id" TEXT NOT NULL,
    "pond_id" TEXT NOT NULL,
    "period_id" TEXT,
    "officer_id" TEXT NOT NULL,
    "harvest_type" "HarvestType" NOT NULL,
    "fish_count" INTEGER NOT NULL,
    "weight_kg" DOUBLE PRECISION NOT NULL,
    "notes" TEXT,
    "confirmation_status" "HarvestConfirmationStatus" NOT NULL DEFAULT 'PENDING_CONFIRMATION',
    "harvest_date" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "harvests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "orders" (
    "id" TEXT NOT NULL,
    "order_number" TEXT NOT NULL,
    "customer_name" TEXT NOT NULL,
    "customer_phone" TEXT NOT NULL,
    "customer_type" TEXT NOT NULL DEFAULT 'Pesanan WhatsApp',
    "product_type" "ProductType" NOT NULL DEFAULT 'LELE_SEGAR',
    "product_detail" TEXT,
    "weight_kg" DOUBLE PRECISION NOT NULL,
    "price_per_kg" INTEGER NOT NULL,
    "total_amount" INTEGER NOT NULL,
    "dp_amount" INTEGER NOT NULL DEFAULT 0,
    "payment_method" "PaymentMethod" NOT NULL DEFAULT 'COD',
    "payment_status" "PaymentStatus" NOT NULL DEFAULT 'BELUM_LUNAS',
    "status" "OrderStatus" NOT NULL DEFAULT 'DIPROSES',
    "pickup_at" TIMESTAMP(3),
    "schedule_note" TEXT,
    "created_by_id" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "orders_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "stock_mutations" (
    "id" TEXT NOT NULL,
    "type" "StockMutationType" NOT NULL,
    "title" TEXT NOT NULL,
    "weight_kg" DOUBLE PRECISION NOT NULL,
    "order_id" TEXT,
    "created_by_id" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "stock_mutations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notifications" (
    "id" TEXT NOT NULL,
    "user_id" TEXT,
    "title" TEXT NOT NULL,
    "message" TEXT NOT NULL,
    "is_read" BOOLEAN NOT NULL DEFAULT false,
    "order_id" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "notifications_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_username_key" ON "users"("username");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "ponds_code_key" ON "ponds"("code");

-- CreateIndex
CREATE UNIQUE INDEX "orders_order_number_key" ON "orders"("order_number");

-- AddForeignKey
ALTER TABLE "cultivation_periods" ADD CONSTRAINT "cultivation_periods_pond_id_fkey" FOREIGN KEY ("pond_id") REFERENCES "ponds"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "period_requests" ADD CONSTRAINT "period_requests_pond_id_fkey" FOREIGN KEY ("pond_id") REFERENCES "ponds"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "monitoring_logs" ADD CONSTRAINT "monitoring_logs_pond_id_fkey" FOREIGN KEY ("pond_id") REFERENCES "ponds"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "monitoring_logs" ADD CONSTRAINT "monitoring_logs_period_id_fkey" FOREIGN KEY ("period_id") REFERENCES "cultivation_periods"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "monitoring_logs" ADD CONSTRAINT "monitoring_logs_officer_id_fkey" FOREIGN KEY ("officer_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "harvests" ADD CONSTRAINT "harvests_pond_id_fkey" FOREIGN KEY ("pond_id") REFERENCES "ponds"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "harvests" ADD CONSTRAINT "harvests_period_id_fkey" FOREIGN KEY ("period_id") REFERENCES "cultivation_periods"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "harvests" ADD CONSTRAINT "harvests_officer_id_fkey" FOREIGN KEY ("officer_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "orders" ADD CONSTRAINT "orders_created_by_id_fkey" FOREIGN KEY ("created_by_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_mutations" ADD CONSTRAINT "stock_mutations_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "orders"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_mutations" ADD CONSTRAINT "stock_mutations_created_by_id_fkey" FOREIGN KEY ("created_by_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;
