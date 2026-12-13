import { describe, expect, it } from "vitest";
import { addDays, intersects, isOnDay, weekStart } from "./schedule";

describe("agenda semanal", () => {
  it("inicia a semana na segunda-feira", () => {
    const monday = weekStart(new Date(2026, 11, 13));
    expect(monday.getDay()).toBe(1);
    expect(monday.getDate()).toBe(7);
  });

  it("exibe sete dias consecutivos", () => {
    const monday = weekStart(new Date(2026, 11, 13));
    expect(addDays(monday, 6).getDay()).toBe(0);
    expect(addDays(monday, 7).getDate()).toBe(14);
  });

  it("identifica uma reserva no dia local da agenda", () => {
    const date = new Date(2026, 11, 14);
    const reservation = {
      id: "1", court_id: "a", starts_at: new Date(2026, 11, 14, 18).toISOString(),
      ends_at: new Date(2026, 11, 14, 19).toISOString(), customer_name: "Cliente",
      customer_phone: "11999990000", status: "confirmed" as const,
    };
    expect(isOnDay(reservation, date)).toBe(true);
    expect(isOnDay(reservation, addDays(date, 1))).toBe(false);
  });

  it("detecta sobreposição e permite horários adjacentes", () => {
    const at = (hour: number) => new Date(2026, 11, 14, hour);
    expect(intersects(at(10), at(11), at(10.5), at(12))).toBe(true);
    expect(intersects(at(10), at(11), at(11), at(12))).toBe(false);
  });
});
