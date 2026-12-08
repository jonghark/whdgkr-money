import { apiRequest } from './client';
import type { Friend } from './types';

export function getAllFriends() {
  return apiRequest<Friend[]>('/friends');
}

export function createFriend(data: Pick<Friend, 'name' | 'email' | 'phone' | 'friendId'>) {
  return apiRequest<Friend>('/friends', {
    method: 'POST',
    body: data,
  });
}
