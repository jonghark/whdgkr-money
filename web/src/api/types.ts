export type RoomStatus = 'ACTIVE' | 'CLOSED' | 'EXPIRED' | string;

export interface Room {
  roomId: number;
  tripId?: number | null;
  title: string;
  roomCode: string;
  expiryDays: number;
  createdAt: string;
  expiresAt: string;
  closedAt?: string | null;
  status: RoomStatus;
  daysRemaining: number;
  isActive: boolean;
  isExpired: boolean;
  isClosed: boolean;
}

export interface AdminRoom {
  roomId: number;
  title: string;
  roomCode: string;
  status: RoomStatus;
  expiryDays: number;
  createdAt?: string | null;
  expiresAt?: string | null;
  closedAt?: string | null;
  participantCount: number;
}

export interface RoomCreateRequest {
  title: string;
  entryPin: string;
  closePin: string;
  expiryDays: number;
  creatorNickname?: string;
}

export interface RoomCreateResponse {
  roomId: number;
  tripId: number;
  title: string;
  roomCode: string;
  expiryDays: number;
  createdAt: string;
  expiresAt: string;
  entryInfo: string;
  closePin: string;
}

export interface RoomAuthRequest {
  roomCode: string;
  pin: string;
  nickname?: string;
  personalPin: string;
}

export interface RoomAuthResponse {
  token: string;
  room: Room;
  participantId?: number | null;
}

export interface Participant {
  id: number;
  name: string;
  isOwner?: boolean;
  deleteYn?: string;
}

export interface PaymentDetail {
  participantId: number;
  participantName: string;
  amount: number;
}

export interface ShareDetail {
  participantId: number;
  participantName: string;
  amount: number;
}

export interface Expense {
  id: number;
  title: string;
  occurredAt: string;
  totalAmount: number;
  currency?: string;
  category?: string;
  createdAt: string;
  settledYn?: string;
  settledAt?: string | null;
  payments?: PaymentDetail[];
  shares?: ShareDetail[];
}

export interface Trip {
  id: number;
  name: string;
  startDate: string;
  endDate: string;
  createdAt: string;
  deleteYn?: string;
  owner?: Participant | null;
  participants?: Participant[];
  expenses?: Expense[];
}

export interface Friend {
  id: number;
  name: string;
  email?: string | null;
  phone?: string | null;
  friendId: string;
  createdAt: string;
}

export interface Settlement {
  totalExpense: number;
  balances: ParticipantBalance[];
  transfers: Transfer[];
}

export interface ParticipantBalance {
  participantId: number;
  participantName: string;
  paidTotal: number;
  shareTotal: number;
  netBalance: number;
}

export interface Transfer {
  fromParticipantId: number;
  fromParticipantName: string;
  toParticipantId: number;
  toParticipantName: string;
  amount: number;
}

export interface Statistics {
  totalExpense: number;
  categoryStats: CategoryStat[];
}

export interface CategoryStat {
  category: string;
  categoryName: string;
  amount: number;
  percentage: number;
}
