export function formatWon(value: number) {
  return `${value.toLocaleString('ko-KR')}원`;
}

export function formatDate(value?: string | null) {
  if (!value) return '-';
  return new Intl.DateTimeFormat('ko-KR', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(new Date(value));
}

export function roomStatusLabel(status: string) {
  if (status === 'ACTIVE') return '활성';
  if (status === 'CLOSED') return '종료';
  if (status === 'EXPIRED') return '만료';
  return status;
}

export function daysRemainingText(daysRemaining: number, isClosed?: boolean, isExpired?: boolean) {
  if (isClosed) return '종료됨';
  if (isExpired) return '만료됨';
  if (daysRemaining === 0) return '오늘 만료';
  if (daysRemaining === 1) return '내일 만료';
  return `D-${daysRemaining}`;
}

export function categoryIcon(category?: string) {
  if (category === 'FOOD') return '🍴';
  if (category === 'ACCOMMODATION') return '🏨';
  if (category === 'TRANSPORTATION') return '🚗';
  if (category === 'ENTERTAINMENT') return '🎭';
  if (category === 'SHOPPING') return '🛍️';
  return '📝';
}

export function categoryName(category?: string) {
  if (category === 'FOOD') return '식비';
  if (category === 'ACCOMMODATION') return '숙박';
  if (category === 'TRANSPORTATION') return '교통';
  if (category === 'ENTERTAINMENT') return '관광';
  if (category === 'SHOPPING') return '쇼핑';
  return '기타';
}
