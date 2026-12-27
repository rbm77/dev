/** GET /payment-period-requests */
export type PaymentPeriodRequestListItem = { id: number; amount: number; startDate?: string; daysToNextPayment: number };

/** GET /payment-period-requests/{id} */
export type PaymentPeriodRequest = { id: number; amount: number; startDate?: string; daysToNextPayment: number };
