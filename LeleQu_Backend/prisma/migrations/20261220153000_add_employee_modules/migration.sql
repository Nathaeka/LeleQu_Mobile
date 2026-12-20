-- CreateEnum
CREATE TYPE "NotificationType" AS ENUM ('NEW_ORDER', 'HARVEST_REQUEST', 'HARVEST_APPROVED', 'HARVEST_REJECTED', 'ORDER_STATUS', 'SYSTEM');

-- AlterTable harvests
ALTER TABLE "harvests"
  ADD COLUMN "commodity_type" TEXT NOT NULL DEFAULT 'Lele Konsumsi',
  ADD COLUMN "confirmed_by_id" TEXT,
  ADD COLUMN "confirmed_at" TIMESTAMP(3),
  ADD COLUMN "rejection_reason" TEXT,
  ADD COLUMN "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ADD COLUMN "updated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ALTER COLUMN "fish_count" SET DEFAULT 0;

-- AlterTable orders
ALTER TABLE "orders"
  ADD COLUMN "assigned_employee_id" TEXT,
  ALTER COLUMN "status" SET DEFAULT 'MENUNGGU';

-- AlterTable notifications
ALTER TABLE "notifications"
  ADD COLUMN "type" "NotificationType" NOT NULL DEFAULT 'NEW_ORDER',
  ADD COLUMN "read_at" TIMESTAMP(3),
  ADD COLUMN "order_number" TEXT,
  ADD COLUMN "updated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;

-- CreateTable pond_assignments
CREATE TABLE "pond_assignments" (
  "id" TEXT NOT NULL,
  "user_id" TEXT NOT NULL,
  "pond_id" TEXT NOT NULL,
  "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "pond_assignments_pkey" PRIMARY KEY ("id")
);

-- CreateTable order_items
CREATE TABLE "order_items" (
  "id" TEXT NOT NULL,
  "order_id" TEXT NOT NULL,
  "product_type" "ProductType" NOT NULL DEFAULT 'LELE_SEGAR',
  "product_name" TEXT NOT NULL,
  "size_grade" TEXT,
  "quantity_kg" DOUBLE PRECISION NOT NULL,
  "fish_count" INTEGER,
  "unit_price" INTEGER NOT NULL,
  "subtotal" INTEGER NOT NULL,
  "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "order_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable order_status_histories
CREATE TABLE "order_status_histories" (
  "id" TEXT NOT NULL,
  "order_id" TEXT NOT NULL,
  "previous_status" "OrderStatus",
  "new_status" "OrderStatus" NOT NULL,
  "changed_by_id" TEXT NOT NULL,
  "note" TEXT,
  "changed_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "order_status_histories_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "pond_assignments_user_id_pond_id_key" ON "pond_assignments"("user_id", "pond_id");

-- AddForeignKey
ALTER TABLE "pond_assignments" ADD CONSTRAINT "pond_assignments_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "pond_assignments" ADD CONSTRAINT "pond_assignments_pond_id_fkey" FOREIGN KEY ("pond_id") REFERENCES "ponds"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "harvests" ADD CONSTRAINT "harvests_confirmed_by_id_fkey" FOREIGN KEY ("confirmed_by_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "orders" ADD CONSTRAINT "orders_assigned_employee_id_fkey" FOREIGN KEY ("assigned_employee_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "order_items" ADD CONSTRAINT "order_items_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "orders"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "order_status_histories" ADD CONSTRAINT "order_status_histories_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "orders"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "order_status_histories" ADD CONSTRAINT "order_status_histories_changed_by_id_fkey" FOREIGN KEY ("changed_by_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "orders"("id") ON DELETE SET NULL ON UPDATE CASCADE;
