import { apiRequest } from './client';
import type { Expense, Settlement, Statistics, Trip } from './types';

export function getTripById(tripId: number) {
  return apiRequest<Trip>(`/trips/${tripId}`);
}

export function createTrip(data: Record<string, unknown>) {
  return apiRequest<Trip>('/trips', {
    method: 'POST',
    body: data,
  });
}

export function createExpense(tripId: number, data: Record<string, unknown>) {
  return apiRequest<Expense>(`/trips/${tripId}/expenses`, {
    method: 'POST',
    body: data,
  });
}

export function deleteExpense(expenseId: number, personalPin?: string) {
  return apiRequest<void>(`/trips/expenses/${expenseId}`, {
    method: 'DELETE',
    body: personalPin ? { personalPin } : undefined,
  });
}

export function updateExpenseSettled(expenseId: number, settled: boolean) {
  return apiRequest<Expense>(`/trips/expenses/${expenseId}/settled`, {
    method: 'PATCH',
    body: { settled },
  });
}

export function getSettlement(tripId: number, scope = 'UNSETTLED') {
  return apiRequest<Settlement>(`/trips/${tripId}/settlement?scope=${encodeURIComponent(scope)}`);
}

export function getStatistics(tripId: number) {
  return apiRequest<Statistics>(`/trips/${tripId}/statistics`);
}
