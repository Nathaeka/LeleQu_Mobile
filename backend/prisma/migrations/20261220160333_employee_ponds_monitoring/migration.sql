/*
  Warnings:

  - A unique constraint covering the columns `[pond_id,period_number]` on the table `cultivation_periods` will be added. If there are existing duplicate values, this will fail.

*/
-- AlterTable
ALTER TABLE "monitoring_logs" ADD COLUMN     "feed_given" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "feed_response" TEXT,
ADD COLUMN     "feed_time_label" TEXT,
ADD COLUMN     "physical_condition" TEXT,
ADD COLUMN     "suspected_issue" TEXT,
ADD COLUMN     "symptoms" TEXT,
ADD COLUMN     "water_cleanliness" TEXT;

-- AlterTable
ALTER TABLE "period_requests" ADD COLUMN     "created_period_id" TEXT,
ADD COLUMN     "review_note" TEXT,
ADD COLUMN     "reviewed_at" TIMESTAMP(3),
ADD COLUMN     "reviewed_by" TEXT;

-- AlterTable
ALTER TABLE "ponds" ADD COLUMN     "created_by_id" TEXT,
ADD COLUMN     "notes" TEXT;

-- CreateIndex
CREATE UNIQUE INDEX "cultivation_periods_pond_id_period_number_key" ON "cultivation_periods"("pond_id", "period_number");

-- AddForeignKey
ALTER TABLE "ponds" ADD CONSTRAINT "ponds_created_by_id_fkey" FOREIGN KEY ("created_by_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "period_requests" ADD CONSTRAINT "period_requests_requested_by_fkey" FOREIGN KEY ("requested_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "period_requests" ADD CONSTRAINT "period_requests_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;
