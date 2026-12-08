import { apiRequest } from './client';
import type { AdminRoom, Room, RoomAuthRequest, RoomAuthResponse, RoomCreateRequest, RoomCreateResponse } from './types';

export function createRoom(request: RoomCreateRequest) {
  return apiRequest<RoomCreateResponse>('/rooms', {
    method: 'POST',
    body: request,
  });
}

export function authenticateRoom(request: RoomAuthRequest) {
  return apiRequest<RoomAuthResponse>('/rooms/auth', {
    method: 'POST',
    body: request,
  });
}

export function getRoomByCode(roomCode: string) {
  return apiRequest<Room>(`/rooms/${roomCode}`);
}

export function closeRoom(roomCode: string, closePin: string) {
  return apiRequest<Room>(`/rooms/${roomCode}/close`, {
    method: 'POST',
    body: { closePin },
  });
}

export function getAdminRooms(masterCode: string) {
  return apiRequest<AdminRoom[]>('/admin/rooms', {
    headers: {
      'X-Master-Code': masterCode,
    },
  });
}
