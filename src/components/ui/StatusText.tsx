import {
  AlertOctagon,
  AlertTriangle,
  CheckCircle2,
  Clock,
  Layers,
  PackageCheck,
  Sprout,
  Truck,
  XCircle,
} from 'lucide-react';
import {
  OrderStatus,
  PeriodStatus,
  PondOperationalStatus,
  PondStatus,
} from '../../types/lelequ';

export function PondStatusLabel({ status }: { status: PondStatus }) {
  if (status === 'Normal') {
    return (
      <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md text-xs font-medium bg-[#DCFCE7] text-[#14532D] whitespace-nowrap shrink-0">
        <CheckCircle2 className="w-3.5 h-3.5 text-[#15803D]" aria-hidden="true" />
        Normal
      </span>
    );
  }
  if (status === 'Perlu Perhatian') {
    return (
      <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md text-xs font-medium bg-[#FEF3C7] text-[#92400E] whitespace-nowrap shrink-0">
        <AlertTriangle className="w-3.5 h-3.5 text-[#B45309]" aria-hidden="true" />
        Perlu Perhatian
      </span>
    );
  }
  return (
    <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md text-xs font-medium bg-[#FEE2E2] text-[#991B1B] whitespace-nowrap shrink-0">
      <AlertOctagon className="w-3.5 h-3.5 text-[#B91C1C]" aria-hidden="true" />
      Kritis
    </span>
  );
}

export function PondOperationalStatusLabel({
  status,
}: {
  status: PondOperationalStatus;
}) {
  switch (status) {
    case 'Aktif':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md text-xs font-medium bg-[#E9F5EE] text-[#134E35] whitespace-nowrap shrink-0">
          Kolam: Aktif
        </span>
      );
    case 'Pasca Panen':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md text-xs font-medium bg-[#FEF3C7] text-[#92400E] whitespace-nowrap shrink-0">
          Kolam: Pasca Panen
        </span>
      );
    case 'Persiapan':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md text-xs font-medium bg-[#E0F2FE] text-[#075985] whitespace-nowrap shrink-0">
          Kolam: Persiapan
        </span>
      );
    case 'Nonaktif':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md text-xs font-medium bg-[#F1F5F9] text-[#475569] whitespace-nowrap shrink-0">
          Kolam: Nonaktif
        </span>
      );
  }
}

export function PeriodStatusLabel({ status }: { status: PeriodStatus }) {
  switch (status) {
    case 'Persiapan':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md text-xs font-medium bg-[#F1F5F9] text-[#334155] whitespace-nowrap shrink-0">
          <Clock className="w-3.5 h-3.5 text-[#475569]" aria-hidden="true" />
          Persiapan
        </span>
      );
    case 'Menunggu Penebaran':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md text-xs font-medium bg-[#E0F2FE] text-[#075985] whitespace-nowrap shrink-0">
          <Clock className="w-3.5 h-3.5 text-[#0369A1]" aria-hidden="true" />
          Menunggu Penebaran
        </span>
      );
    case 'Pembesaran':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md text-xs font-medium bg-[#DCFCE7] text-[#14532D] whitespace-nowrap shrink-0">
          <Sprout className="w-3.5 h-3.5 text-[#15803D]" aria-hidden="true" />
          Pembesaran
        </span>
      );
    case 'Siap Panen':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md text-xs font-medium bg-[#D1FAE5] text-[#065F46] whitespace-nowrap shrink-0">
          <Layers className="w-3.5 h-3.5 text-[#047857]" aria-hidden="true" />
          Siap Panen
        </span>
      );
    case 'Panen':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md text-xs font-medium bg-[#FEF3C7] text-[#92400E] whitespace-nowrap shrink-0">
          <PackageCheck className="w-3.5 h-3.5 text-[#B45309]" aria-hidden="true" />
          Panen
        </span>
      );
    case 'Selesai':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md text-xs font-medium bg-[#F1F5F9] text-[#475569] whitespace-nowrap shrink-0">
          <CheckCircle2 className="w-3.5 h-3.5 text-[#475569]" aria-hidden="true" />
          Selesai
        </span>
      );
  }
}

export function OrderStatusLabel({ status }: { status: OrderStatus }) {
  switch (status) {
    case 'Menunggu':
      return (
        <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md text-xs font-medium bg-[#F1F5F9] text-[#334155] whitespace-nowrap shrink-0">
          <Clock className="w-3.5 h-3.5 text-[#475569]" aria-hidden="true" />
          Menunggu
        </span>
      );
    case 'Diproses':
      return (
        <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md text-xs font-medium bg-[#FEF3C7] text-[#92400E] whitespace-nowrap shrink-0">
          <PackageCheck className="w-3.5 h-3.5 text-[#B45309]" aria-hidden="true" />
          Diproses
        </span>
      );
    case 'Siap Kirim':
      return (
        <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md text-xs font-medium bg-[#E0F2FE] text-[#075985] whitespace-nowrap shrink-0">
          <Truck className="w-3.5 h-3.5 text-[#0369A1]" aria-hidden="true" />
          Siap Kirim
        </span>
      );
    case 'Selesai':
      return (
        <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md text-xs font-medium bg-[#DCFCE7] text-[#14532D] whitespace-nowrap shrink-0">
          <CheckCircle2 className="w-3.5 h-3.5 text-[#15803D]" aria-hidden="true" />
          Selesai
        </span>
      );
    case 'Dibatalkan':
      return (
        <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md text-xs font-medium bg-[#FEE2E2] text-[#991B1B] whitespace-nowrap shrink-0">
          <XCircle className="w-3.5 h-3.5 text-[#B91C1C]" aria-hidden="true" />
          Dibatalkan
        </span>
      );
  }
}
