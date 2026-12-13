export type Reservation = {
  id: string;
  court_id: string;
  starts_at: string;
  ends_at: string;
  customer_name: string;
  customer_phone: string;
  status: "confirmed" | "cancelled";
};

export type Court = { id: string; name: string; hourly_rate: number };

export function weekStart(date: Date) {
  const value = new Date(date);
  value.setHours(0, 0, 0, 0);
  value.setDate(value.getDate() - ((value.getDay() + 6) % 7));
  return value;
}

export function addDays(date: Date, count: number) {
  const value = new Date(date);
  value.setDate(value.getDate() + count);
  return value;
}

export function localDateTime(date: Date, time: string) {
  const [hours, minutes] = time.split(":").map(Number);
  const value = new Date(date);
  value.setHours(hours, minutes, 0, 0);
  return value.toISOString();
}

export function formatTime(value: string) {
  return new Intl.DateTimeFormat("pt-BR", { hour: "2-digit", minute: "2-digit" }).format(new Date(value));
}

export function formatDate(value: Date, options?: Intl.DateTimeFormatOptions) {
  return new Intl.DateTimeFormat("pt-BR", options ?? { day: "2-digit", month: "2-digit" }).format(value);
}

export function intersects(aStart: Date, aEnd: Date, bStart: Date, bEnd: Date) {
  return aStart < bEnd && bStart < aEnd;
}

export function isOnDay(reservation: Reservation, date: Date) {
  const starts = new Date(reservation.starts_at);
  return starts.getFullYear() === date.getFullYear()
    && starts.getMonth() === date.getMonth()
    && starts.getDate() === date.getDate();
}
