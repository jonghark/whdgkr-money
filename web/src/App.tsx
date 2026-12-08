import { FormEvent, useEffect, useMemo, useState } from 'react';
import {
  BarChart3,
  Calculator,
  Plane,
  Copy,
  Download,
  DoorOpen,
  Home,
  LayoutDashboard,
  LogOut,
  Plus,
  ReceiptText,
  RefreshCcw,
  Share2,
  Settings,
  ShieldCheck,
  Users,
} from 'lucide-react';
import { apiBaseUrl, clearAccessToken, saveAccessToken } from './api/client';
import { authenticateRoom, createRoom, getAdminRooms, getRoomByCode } from './api/rooms';
import { getAllFriends } from './api/friends';
import { createExpense, deleteExpense, getSettlement, getStatistics, getTripById } from './api/trips';
import type { AdminRoom, Friend, Room, Settlement, Statistics, Trip } from './api/types';
import { categoryIcon, categoryName, daysRemainingText, formatDate, formatWon, roomStatusLabel } from './utils/format';

type View = 'home' | 'createRoom' | 'joinRoom' | 'room' | 'trip' | 'addExpense' | 'dashboard' | 'settlement' | 'statistics' | 'friends' | 'admin';

const expiryOptions = [1, 3, 7, 14, 30, 0];
const categories = ['FOOD', 'ACCOMMODATION', 'TRANSPORTATION', 'ENTERTAINMENT', 'SHOPPING', 'OTHER'];

export function App() {
  const [view, setView] = useState<View>('home');
  const [roomCode, setRoomCode] = useState('');
  const [room, setRoom] = useState<Room | null>(null);
  const [trip, setTrip] = useState<Trip | null>(null);
  const [settlement, setSettlement] = useState<Settlement | null>(null);
  const [statistics, setStatistics] = useState<Statistics | null>(null);
  const [friends, setFriends] = useState<Friend[]>([]);
  const [adminRooms, setAdminRooms] = useState<AdminRoom[]>([]);
  const [message, setMessage] = useState('');
  const [loading, setLoading] = useState(false);
  const [createdInfo, setCreatedInfo] = useState<{ title: string; entryInfo: string; closePin: string; roomCode: string } | null>(null);
  const [selectedExpiry, setSelectedExpiry] = useState(7);

  const activeParticipants = useMemo(() => (trip?.participants ?? []).filter((p) => p.deleteYn !== 'Y'), [trip]);
  const totalExpense = useMemo(() => trip?.expenses?.reduce((sum, expense) => sum + expense.totalAmount, 0) ?? 0, [trip]);

  async function run(action: () => Promise<void>) {
    setLoading(true);
    setMessage('');
    try {
      await action();
    } catch (error) {
      setMessage(error instanceof Error ? error.message : '요청 처리 중 오류가 발생했습니다.');
    } finally {
      setLoading(false);
    }
  }

  async function loadRoom(code: string, nextView: View = 'room') {
    const normalized = code.trim().toUpperCase();
    if (!normalized) return;

    await run(async () => {
      const nextRoom = await getRoomByCode(normalized);
      setRoom(nextRoom);
      setRoomCode(nextRoom.roomCode);
      localStorage.setItem('whdgkr:lastRoomCode', nextRoom.roomCode);

      if (nextRoom.tripId) {
        setTrip(await getTripById(nextRoom.tripId));
      } else {
        setTrip(null);
      }
      setView(nextView);
    });
  }

  async function openAdminRoom(code: string) {
    const normalized = code.trim().toUpperCase();
    if (!normalized) return;

    await run(async () => {
      const nextRoom = await getRoomByCode(normalized);
      setRoom(nextRoom);
      setRoomCode(nextRoom.roomCode);
      setTrip(nextRoom.tripId ? await getTripById(nextRoom.tripId) : null);
      setSettlement(null);
      setStatistics(null);
      localStorage.setItem('whdgkr:lastRoomCode', nextRoom.roomCode);
      setView('room');
    });
  }

  async function refreshTrip(nextView = view) {
    if (!room?.tripId) {
      setMessage('이 방에는 아직 여행 정보가 없습니다.');
      return;
    }
    await run(async () => {
      setTrip(await getTripById(room.tripId!));
      setView(nextView);
    });
  }

  async function handleCreateRoom(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    const entryPin = String(form.get('entryPin') ?? '');
    const closePin = String(form.get('closePin') ?? '');
    const expiryDays = selectedExpiry === 0 ? Number(form.get('customExpiryDays') ?? 0) : selectedExpiry;

    if (entryPin.length !== 6 || closePin.length !== 6) {
      setMessage('입장 PIN과 종료 PIN은 6자리 숫자로 입력해주세요.');
      return;
    }
    if (entryPin === closePin) {
      setMessage('종료 PIN은 입장 PIN과 다르게 설정해주세요.');
      return;
    }
    if (expiryDays < 1 || expiryDays > 365) {
      setMessage('만료 일수는 1일 ~ 365일 사이로 입력해주세요.');
      return;
    }

    await run(async () => {
      const response = await createRoom({
        title: String(form.get('title') ?? '').trim(),
        entryPin,
        closePin,
        expiryDays,
        creatorNickname: String(form.get('creatorNickname') ?? '').trim() || undefined,
      });
      const auth = await authenticateRoom({
        roomCode: response.roomCode,
        pin: entryPin,
        nickname: String(form.get('creatorNickname') ?? '').trim() || undefined,
        personalPin: closePin,
      });
      saveAccessToken(auth.token);
      if (auth.participantId) localStorage.setItem('whdgkr:participantId', String(auth.participantId));
      localStorage.setItem('whdgkr:personalPin', closePin);
      setCreatedInfo({ title: response.title, entryInfo: response.entryInfo, closePin: response.closePin, roomCode: response.roomCode });
      setRoom(auth.room);
      setRoomCode(auth.room.roomCode);
      localStorage.setItem('whdgkr:lastRoomCode', auth.room.roomCode);
      if (auth.room.tripId) setTrip(await getTripById(auth.room.tripId));
      setView('room');
    });
  }

  async function handleJoinRoom(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    const code = String(form.get('roomCode') ?? '').trim().toUpperCase();
    const pin = String(form.get('pin') ?? '');
    const personalPin = String(form.get('personalPin') ?? '');

    if (code.length !== 6 || pin.length !== 6 || personalPin.length !== 4) {
      setMessage('방 코드 6자리, 입장 PIN 6자리, 개인 PIN 4자리를 입력해주세요.');
      return;
    }

    await run(async () => {
      const auth = await authenticateRoom({
        roomCode: code,
        pin,
        nickname: String(form.get('nickname') ?? '').trim() || undefined,
        personalPin,
      });
      saveAccessToken(auth.token);
      if (auth.participantId) localStorage.setItem('whdgkr:participantId', String(auth.participantId));
      localStorage.setItem('whdgkr:personalPin', personalPin);
      setRoom(auth.room);
      setRoomCode(auth.room.roomCode);
      localStorage.setItem('whdgkr:lastRoomCode', auth.room.roomCode);
      if (auth.room.tripId) setTrip(await getTripById(auth.room.tripId));
      setView('room');
    });
  }

  async function handleAddExpense(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!trip) return;
    const form = new FormData(event.currentTarget);
    const payerId = Number(form.get('payerId'));
    const totalAmount = Number(String(form.get('totalAmount') ?? '').replaceAll(',', ''));
    const shareIds = form.getAll('shareIds').map(Number);

    if (!payerId || totalAmount <= 0 || shareIds.length === 0) {
      setMessage('결제자, 금액, 나눌 사람을 모두 입력해주세요.');
      return;
    }

    const shareAmount = Math.floor(totalAmount / shareIds.length);
    const remainder = totalAmount % shareIds.length;
    const ownerId = activeParticipants.find((p) => p.isOwner)?.id ?? shareIds[0];

    await run(async () => {
      await createExpense(trip.id, {
        title: String(form.get('title') ?? '').trim(),
        occurredAt: `${String(form.get('occurredAt'))}T12:00:00`,
        totalAmount,
        currency: 'KRW',
        category: String(form.get('category') ?? 'OTHER'),
        payments: [{ participantId: payerId, amount: totalAmount }],
        shares: shareIds.map((id) => ({ participantId: id, amount: shareAmount + (id === ownerId ? remainder : 0) })),
      });
      await refreshTrip('trip');
      setMessage('지출이 추가되었습니다!');
    });
  }

  async function handleDeleteExpense(expenseId: number) {
    const personalPin = localStorage.getItem('whdgkr:personalPin') ?? window.prompt('개인 PIN (4자리)') ?? '';
    await run(async () => {
      await deleteExpense(expenseId, personalPin);
      await refreshTrip('trip');
      setMessage('지출이 삭제되었습니다.');
    });
  }

  async function loadSettlement() {
    if (!room?.tripId) {
      setMessage('이 방에는 아직 정산할 여행 정보가 없습니다.');
      return;
    }
    await run(async () => {
      setSettlement(await getSettlement(room.tripId!));
      setView('settlement');
    });
  }

  async function loadDashboard() {
    if (!room?.tripId) {
      setMessage('이 방에는 아직 대시보드로 볼 여행 정보가 없습니다.');
      return;
    }
    await run(async () => {
      const [nextTrip, nextSettlement, nextStatistics] = await Promise.all([
        getTripById(room.tripId!),
        getSettlement(room.tripId!),
        getStatistics(room.tripId!),
      ]);
      setTrip(nextTrip);
      setSettlement(nextSettlement);
      setStatistics(nextStatistics);
      setView('dashboard');
    });
  }

  async function loadStatistics() {
    if (!room?.tripId) {
      setMessage('이 방에는 아직 통계로 볼 여행 정보가 없습니다.');
      return;
    }
    await run(async () => {
      setStatistics(await getStatistics(room.tripId!));
      setView('statistics');
    });
  }

  async function loadFriends() {
    await run(async () => {
      setFriends(await getAllFriends());
      setView('friends');
    });
  }

  async function handleAdmin(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const masterCode = String(new FormData(event.currentTarget).get('masterCode') ?? '');
    await run(async () => setAdminRooms(await getAdminRooms(masterCode)));
  }

  function leaveRoom() {
    clearAccessToken();
    setRoom(null);
    setTrip(null);
    setSettlement(null);
    setStatistics(null);
    setCreatedInfo(null);
    setView('home');
    setMessage('방에서 나왔습니다.');
  }

  useEffect(() => {
    const savedRoomCode = localStorage.getItem('whdgkr:lastRoomCode');
    const sharedRoomCode = new URLSearchParams(window.location.search).get('room');
    if (sharedRoomCode) setRoomCode(sharedRoomCode.toUpperCase());
    else if (savedRoomCode) setRoomCode(savedRoomCode);
  }, []);

  return (
    <main className="app-shell">
      <aside className="sidebar">
        <div className="brand">
          <span className="brand-mark"><Plane size={24} /></span>
          <div><strong>TripSplite</strong><small>여행 경비를 쉽게 나눠요</small></div>
        </div>
        <nav className="nav">
          <button className={view === 'home' ? 'active' : ''} onClick={() => setView('home')}><Home size={18} /> 홈</button>
          <button className={view === 'createRoom' ? 'active' : ''} onClick={() => setView('createRoom')}><Plus size={18} /> 새 방 만들기</button>
          <button className={view === 'joinRoom' ? 'active' : ''} onClick={() => setView('joinRoom')}><DoorOpen size={18} /> 방 입장하기</button>
          <button className={view === 'room' ? 'active' : ''} onClick={() => setView('room')}><ShieldCheck size={18} /> 방 상세</button>
          <button className={view === 'trip' ? 'active' : ''} onClick={() => refreshTrip('trip')}><ReceiptText size={18} /> 지출 관리</button>
          <button className={view === 'dashboard' ? 'active' : ''} onClick={loadDashboard}><LayoutDashboard size={18} /> 대시보드</button>
          <button className={view === 'settlement' ? 'active' : ''} onClick={loadSettlement}><Calculator size={18} /> 정산</button>
          <button className={view === 'statistics' ? 'active' : ''} onClick={loadStatistics}><BarChart3 size={18} /> 통계</button>
          <button className={view === 'friends' ? 'active' : ''} onClick={loadFriends}><Users size={18} /> 친구</button>
          <button className={view === 'admin' ? 'active' : ''} onClick={() => setView('admin')}><Settings size={18} /> 관리</button>
        </nav>
        <div className="api-box"><span>API</span><code>{apiBaseUrl}</code></div>
      </aside>

      <section className="content">
        <header className="topbar">
          <div><h1>{viewTitle(view)}</h1><p>{room ? `${room.title} · ${room.roomCode}` : '방을 만들거나 입장해서 정산을 시작하세요.'}</p></div>
          <div className="toolbar">
            <button className="icon-button" onClick={() => roomCode && loadRoom(roomCode, view)} aria-label="새로고침"><RefreshCcw size={18} /></button>
            {room && <button className="icon-button danger" onClick={leaveRoom} aria-label="방 나가기"><LogOut size={18} /></button>}
          </div>
        </header>
        {message && <div className="notice">{message}</div>}
        {loading && <div className="loading">불러오는 중...</div>}
        {createdInfo && <CreatedDialog info={createdInfo} onClose={() => setCreatedInfo(null)} />}

        {view === 'home' && <HomeView onCreate={() => setView('createRoom')} onJoin={() => setView('joinRoom')} />}
        {view === 'createRoom' && <CreateRoomView selectedExpiry={selectedExpiry} setSelectedExpiry={setSelectedExpiry} onSubmit={handleCreateRoom} />}
        {view === 'joinRoom' && <JoinRoomView roomCode={roomCode} setRoomCode={setRoomCode} onSubmit={handleJoinRoom} />}
        {view === 'room' && <RoomDetailView room={room} goTrip={() => refreshTrip('trip')} goDashboard={loadDashboard} goSettlement={loadSettlement} goStatistics={loadStatistics} />}
        {view === 'trip' && <TripDetailView trip={trip} room={room} totalExpense={totalExpense} goAdd={() => setView('addExpense')} goDashboard={loadDashboard} goSettlement={loadSettlement} goStatistics={loadStatistics} onDeleteExpense={handleDeleteExpense} />}
        {view === 'addExpense' && <AddExpenseView trip={trip} onSubmit={handleAddExpense} onCancel={() => setView('trip')} />}
        {view === 'dashboard' && <DashboardView room={room} trip={trip} settlement={settlement} statistics={statistics} />}
        {view === 'settlement' && <SettlementView settlement={settlement} />}
        {view === 'statistics' && <StatisticsView statistics={statistics} />}
        {view === 'friends' && <FriendsView friends={friends} reload={loadFriends} />}
        {view === 'admin' && <AdminView rooms={adminRooms} onSubmit={handleAdmin} onOpenRoom={openAdminRoom} />}
      </section>
    </main>
  );
}

function HomeView({ onCreate, onJoin }: { onCreate: () => void; onJoin: () => void }) {
  return <section className="home-screen">
    <Plane size={80} className="home-logo" />
    <h2>TripSplite</h2>
    <p>여행 경비를 쉽게 나눠요</p>
    <div className="home-actions">
      <button className="primary large" onClick={onCreate}><Plus size={18} /> 새 방 만들기</button>
      <button className="secondary large" onClick={onJoin}><DoorOpen size={18} /> 방 입장하기</button>
    </div>
    <div className="info-panel"><strong>사용 방법</strong><p>1. 방장이 새 방을 만들고 코드와 PIN을 공유<br />2. 친구들이 코드와 PIN으로 방 입장<br />3. 여행 중 지출 내역 공유<br />4. 여행 후 자동으로 정산 계산</p></div>
  </section>;
}

function CreateRoomView({ selectedExpiry, setSelectedExpiry, onSubmit }: { selectedExpiry: number; setSelectedExpiry: (value: number) => void; onSubmit: (event: FormEvent<HTMLFormElement>) => void }) {
  return <section className="panel narrow"><h2>새 방 만들기</h2><form className="form" onSubmit={onSubmit}>
    <label>방 제목<input name="title" required placeholder="제주도 여행" /></label>
    <label>입장 PIN (6자리 숫자)<input name="entryPin" required minLength={6} maxLength={6} inputMode="numeric" placeholder="123456" /></label>
    <label>종료 PIN (6자리 숫자)<input name="closePin" required minLength={6} maxLength={6} inputMode="numeric" placeholder="654321" /></label>
    <label>닉네임 (선택)<input name="creatorNickname" placeholder="철수" /></label>
    <div><strong>만료 기간 (생성 후 수정 불가)</strong><div className="segments">{expiryOptions.map((value) => <button type="button" className={selectedExpiry === value ? 'selected' : ''} onClick={() => setSelectedExpiry(value)} key={value}>{value === 0 ? '기타' : `${value}일`}</button>)}</div></div>
    {selectedExpiry === 0 ? <label>만료 일수<input name="customExpiryDays" type="number" min="1" max="365" placeholder="60" /></label> : <p className="helper">선택: {selectedExpiry}일 후 자동 만료</p>}
    <button className="primary large" type="submit">방 만들기</button>
  </form></section>;
}

function JoinRoomView({ roomCode, setRoomCode, onSubmit }: { roomCode: string; setRoomCode: (value: string) => void; onSubmit: (event: FormEvent<HTMLFormElement>) => void }) {
  return <section className="panel narrow"><h2>방 입장하기</h2><form className="form" onSubmit={onSubmit}>
    <label>방 코드 (6자리)<input name="roomCode" required maxLength={6} value={roomCode} onChange={(event) => setRoomCode(event.target.value.toUpperCase())} placeholder="VE7MX7" /></label>
    <label>입장 PIN (6자리 숫자)<input name="pin" required maxLength={6} type="password" inputMode="numeric" placeholder="123456" /></label>
    <label>닉네임<input name="nickname" placeholder="영희" /></label>
    <label>개인 PIN (4자리 숫자)<input name="personalPin" required maxLength={4} type="password" inputMode="numeric" placeholder="1234" /></label>
    <button className="primary large" type="submit">입장하기</button>
  </form><div className="info-panel"><strong>방 입장 방법</strong><p>방 코드와 입장 PIN을 입력하고, 내 지출 수정/삭제에 사용할 개인 PIN을 설정하세요.</p></div></section>;
}

function RoomDetailView({ room, goTrip, goDashboard, goSettlement, goStatistics }: { room: Room | null; goTrip: () => void; goDashboard: () => void; goSettlement: () => void; goStatistics: () => void }) {
  if (!room) return <p className="empty">방 정보가 없습니다. 홈에서 방을 만들거나 입장하세요.</p>;
  return <div className="stack"><section className="panel"><div className="title-row"><ShieldCheck /><h2>{room.title}</h2></div><div className="info-list"><Info label="방 코드" value={room.roomCode} copy /><Info label="상태" value={roomStatusLabel(room.status)} /><Info label="남은 기간" value={daysRemainingText(room.daysRemaining, room.isClosed, room.isExpired)} /><Info label="만료 예정" value={formatDate(room.expiresAt)} /></div></section><section className="panel"><h2>빠른 작업</h2><button className="list-action" onClick={goDashboard}><LayoutDashboard /> 대시보드</button><button className="list-action" onClick={goTrip}><ReceiptText /> 지출 관리</button><button className="list-action" onClick={goSettlement}><Calculator /> 정산하기</button><button className="list-action" onClick={goStatistics}><BarChart3 /> 통계 보기</button></section><button className="primary large" onClick={() => navigator.clipboard?.writeText(room.roomCode)}><Copy size={18} /> 방 코드 복사</button></div>;
}

function TripDetailView({ trip, room, totalExpense, goAdd, goDashboard, goSettlement, goStatistics, onDeleteExpense }: { trip: Trip | null; room: Room | null; totalExpense: number; goAdd: () => void; goDashboard: () => void; goSettlement: () => void; goStatistics: () => void; onDeleteExpense: (expenseId: number) => void }) {
  if (!trip) return <p className="empty">Trip 정보를 찾을 수 없습니다.</p>;
  const active = (trip.participants ?? []).filter((p) => p.deleteYn !== 'Y');
  return <div className="stack"><section className="trip-hero"><div><h2>{trip.name}</h2><p>{formatDate(trip.startDate)} - {formatDate(trip.endDate)}</p><p>대표: {trip.owner?.name ?? '-'}</p><p>동행자 {active.length}명: {active.map((p) => p.name).join(', ')}</p></div></section><div className="stats"><div><span>총 지출</span><strong>{formatWon(totalExpense)}</strong></div><div><span>동행자</span><strong>{active.length}명</strong></div><div><span>지출 내역</span><strong>{trip.expenses?.length ?? 0}건</strong></div></div><div className="toolbar left"><button className="primary" onClick={goAdd}><Plus size={18} /> 지출 추가</button><button className="secondary" onClick={goDashboard}><LayoutDashboard size={18} /> 대시보드</button><button className="secondary" onClick={() => exportTripCsv(room, trip, null, null)}><Download size={18} /> CSV</button><button className="secondary" onClick={goSettlement}><Calculator size={18} /> 정산 상세</button><button className="secondary" onClick={goStatistics}><BarChart3 size={18} /> 통계</button></div><section className="panel"><h2>지출 목록</h2><div className="table">{(trip.expenses ?? []).map((expense) => <div className="expense-row" key={expense.id}><div><strong>{categoryIcon(expense.category)} {expense.title}</strong><span>{categoryName(expense.category)} · {formatDate(expense.occurredAt)}</span></div><strong>{formatWon(expense.totalAmount)}</strong><button className="text-danger" onClick={() => onDeleteExpense(expense.id)}>삭제</button></div>)}{!trip.expenses?.length && <p className="empty">아직 등록된 지출이 없습니다.</p>}</div></section></div>;
}

function AddExpenseView({ trip, onSubmit, onCancel }: { trip: Trip | null; onSubmit: (event: FormEvent<HTMLFormElement>) => void; onCancel: () => void }) {
  if (!trip) return <p className="empty">Trip 정보를 먼저 불러오세요.</p>;
  const active = (trip.participants ?? []).filter((p) => p.deleteYn !== 'Y');
  return <section className="panel narrow"><h2>지출 추가</h2><form className="form" onSubmit={onSubmit}><label>설명<input name="title" required placeholder="예: 저녁 식사" /></label><label>금액<input name="totalAmount" required inputMode="numeric" placeholder="50000" /></label><label>날짜<input name="occurredAt" required type="date" defaultValue={trip.startDate?.slice(0, 10)} /></label><label>카테고리<select name="category" defaultValue="OTHER">{categories.map((category) => <option value={category} key={category}>{categoryIcon(category)} {categoryName(category)}</option>)}</select></label><label>결제자<select name="payerId" required><option value="">선택</option>{active.map((p) => <option value={p.id} key={p.id}>{p.name}</option>)}</select></label><div><strong>나눌 사람</strong><div className="check-grid">{active.map((p) => <label key={p.id}><input name="shareIds" type="checkbox" value={p.id} /> {p.name}</label>)}</div></div><div className="toolbar left"><button className="primary" type="submit">저장</button><button className="secondary" type="button" onClick={onCancel}>취소</button></div></form></section>;
}

function SettlementView({ settlement }: { settlement: Settlement | null }) {
  if (!settlement) return <p className="empty">정산 정보를 불러오세요.</p>;
  return <div className="stack"><section className="trip-hero centered"><Calculator size={48} /><h2>정산 요약</h2><p>총 지출: {formatWon(settlement.totalExpense)}</p><p>{settlement.balances.length}명 참가</p></section><section className="panel"><h2>개인별 정산 현황</h2>{settlement.balances.map((b) => <div className="balance-row" key={b.participantId}><div className="avatar">{b.participantName[0]}</div><div><strong>{b.participantName}</strong><span>실제 지출: {formatWon(b.paidTotal)} · 부담 금액: {formatWon(b.shareTotal)}</span></div><strong className={b.netBalance > 0 ? 'positive' : b.netBalance < 0 ? 'negative' : ''}>{b.netBalance > 0 ? '+' : ''}{formatWon(b.netBalance)}</strong></div>)}</section><section className="panel"><h2>정산 방법</h2>{settlement.transfers.map((t) => <div className="transfer-row" key={`${t.fromParticipantId}-${t.toParticipantId}-${t.amount}`}><span>{t.fromParticipantName} → {t.toParticipantName}</span><strong>{formatWon(t.amount)}</strong></div>)}{!settlement.transfers.length && <p className="empty">모든 정산이 완료되었습니다.</p>}</section></div>;
}

function DashboardView({ room, trip, settlement, statistics }: { room: Room | null; trip: Trip | null; settlement: Settlement | null; statistics: Statistics | null }) {
  if (!room || !trip) return <p className="empty">대시보드 정보를 불러오세요.</p>;
  const active = (trip.participants ?? []).filter((p) => p.deleteYn !== 'Y');
  const expenseCount = trip.expenses?.length ?? 0;
  const averagePerPerson = active.length ? Math.round((settlement?.totalExpense ?? 0) / active.length) : 0;
  const biggestExpense = [...(trip.expenses ?? [])].sort((a, b) => b.totalAmount - a.totalAmount)[0];
  const topCategory = [...(statistics?.categoryStats ?? [])].sort((a, b) => b.amount - a.amount)[0];
  const shareUrl = `${window.location.origin}${window.location.pathname}?room=${encodeURIComponent(room.roomCode)}`;

  return <div className="stack">
    <section className="dashboard-hero">
      <div>
        <span className="eyebrow">웹 전용 대시보드</span>
        <h2>{trip.name}</h2>
        <p>{room.title} · {room.roomCode} · {formatDate(trip.startDate)} - {formatDate(trip.endDate)}</p>
      </div>
      <div className="toolbar">
        <button className="secondary" onClick={() => navigator.clipboard?.writeText(shareUrl)}><Share2 size={18} /> 공유 링크</button>
        <button className="primary" onClick={() => exportTripCsv(room, trip, settlement, statistics)}><Download size={18} /> CSV 내보내기</button>
      </div>
    </section>

    <div className="dashboard-grid">
      <MetricCard label="총 지출" value={formatWon(settlement?.totalExpense ?? 0)} />
      <MetricCard label="1인 평균" value={formatWon(averagePerPerson)} />
      <MetricCard label="동행자" value={`${active.length}명`} />
      <MetricCard label="지출 내역" value={`${expenseCount}건`} />
    </div>

    <div className="dashboard-columns">
      <section className="panel">
        <div className="section-header"><h2>정산 우선순위</h2><span>{settlement?.transfers.length ?? 0}건</span></div>
        <div className="table compact">
          {(settlement?.transfers ?? []).slice(0, 5).map((transfer) => <div className="transfer-row" key={`${transfer.fromParticipantId}-${transfer.toParticipantId}-${transfer.amount}`}>
            <span>{transfer.fromParticipantName} → {transfer.toParticipantName}</span>
            <strong>{formatWon(transfer.amount)}</strong>
          </div>)}
          {!settlement?.transfers.length && <p className="empty">현재 필요한 송금이 없습니다.</p>}
        </div>
      </section>

      <section className="panel">
        <div className="section-header"><h2>지출 인사이트</h2><span>{topCategory?.categoryName ?? '분석 대기'}</span></div>
        <div className="insight-list">
          <Insight label="가장 큰 지출" value={biggestExpense ? `${biggestExpense.title} · ${formatWon(biggestExpense.totalAmount)}` : '아직 지출 없음'} />
          <Insight label="최다 카테고리" value={topCategory ? `${categoryIcon(topCategory.category)} ${topCategory.categoryName} · ${formatWon(topCategory.amount)}` : '아직 통계 없음'} />
          <Insight label="공유 링크" value={shareUrl} />
        </div>
      </section>
    </div>

    <section className="panel">
      <div className="section-header"><h2>개인별 현황</h2><span>받을 돈과 낼 돈</span></div>
      {(settlement?.balances ?? []).map((balance) => <div className="balance-row" key={balance.participantId}>
        <div className="avatar">{balance.participantName[0]}</div>
        <div><strong>{balance.participantName}</strong><span>쓴 돈 {formatWon(balance.paidTotal)} · 부담 {formatWon(balance.shareTotal)}</span></div>
        <strong className={balance.netBalance > 0 ? 'positive' : balance.netBalance < 0 ? 'negative' : ''}>{balance.netBalance > 0 ? '+' : ''}{formatWon(balance.netBalance)}</strong>
      </div>)}
      {!settlement?.balances.length && <p className="empty">정산 데이터가 없습니다.</p>}
    </section>
  </div>;
}

function StatisticsView({ statistics }: { statistics: Statistics | null }) {
  if (!statistics) return <p className="empty">통계 정보를 불러오세요.</p>;
  return <div className="stack"><section className="trip-hero centered"><BarChart3 size={48} /><h2>지출 통계</h2><p>총 지출: {formatWon(statistics.totalExpense)}</p></section><section className="panel"><h2>카테고리별 지출</h2>{statistics.categoryStats.map((stat) => <div className="stat-row" key={stat.category}><span>{categoryIcon(stat.category)} {stat.categoryName}</span><div className="bar"><i style={{ width: `${Math.min(stat.percentage, 100)}%` }} /></div><strong>{formatWon(stat.amount)} · {stat.percentage.toFixed(1)}%</strong></div>)}{!statistics.categoryStats.length && <p className="empty">아직 등록된 지출 내역이 없습니다.</p>}</section></div>;
}

function FriendsView({ friends, reload }: { friends: Friend[]; reload: () => void }) {
  return <section className="panel"><div className="section-header"><h2>친구 목록</h2><button onClick={reload}>다시 불러오기</button></div><div className="table">{friends.map((friend) => <div className="row" key={friend.id}><span>{friend.name}</span><span>{friend.email ?? friend.phone ?? '-'}</span><strong>{friend.friendId}</strong></div>)}{!friends.length && <p className="empty">친구 목록이 비어 있습니다.</p>}</div></section>;
}

function AdminView({ rooms, onSubmit, onOpenRoom }: { rooms: AdminRoom[]; onSubmit: (event: FormEvent<HTMLFormElement>) => void; onOpenRoom: (roomCode: string) => void }) {
  return <section className="panel"><h2>관리자 방 목록</h2><form className="inline-form" onSubmit={onSubmit}><input name="masterCode" defaultValue="TRIPSPLITE_ADMIN_2026" placeholder="마스터 코드" /><button className="primary" type="submit">조회</button></form><div className="table">{rooms.map((room) => <button className="row admin-room-button" key={room.roomId} onClick={() => onOpenRoom(room.roomCode)}><span>{room.title}</span><span>{room.roomCode} · {roomStatusLabel(room.status)}</span><strong>{room.participantCount}명</strong></button>)}{!rooms.length && <p className="empty">조회된 방이 없습니다.</p>}</div></section>;
}

function CreatedDialog({ info, onClose }: { info: { title: string; entryInfo: string; closePin: string; roomCode: string }; onClose: () => void }) {
  return <div className="modal"><div className="dialog"><h2>방 생성 완료!</h2><p>방 제목: {info.title}</p><hr /><strong>입장 정보 (친구에게 공유하세요)</strong><code>{info.entryInfo}</code><strong className="negative">종료 PIN (방장만 보관)</strong><code className="danger-code">{info.closePin}</code><p className="negative">종료 PIN을 분실하면 방을 조기 종료할 수 없습니다.</p><button className="primary" onClick={onClose}>방 입장하기</button></div></div>;
}

function Info({ label, value, copy }: { label: string; value: string; copy?: boolean }) {
  return <div className="info-row"><span>{label}</span><strong>{value}</strong>{copy && <button onClick={() => navigator.clipboard?.writeText(value)} aria-label="복사"><Copy size={16} /></button>}</div>;
}

function MetricCard({ label, value }: { label: string; value: string }) {
  return <div className="metric-card"><span>{label}</span><strong>{value}</strong></div>;
}

function Insight({ label, value }: { label: string; value: string }) {
  return <div className="insight-row"><span>{label}</span><strong>{value}</strong></div>;
}

function exportTripCsv(room: Room | null, trip: Trip, settlement: Settlement | null, statistics: Statistics | null) {
  const rows = [
    ['section', 'date', 'title', 'category', 'participant', 'counterparty', 'amount'],
    ...((trip.expenses ?? []).map((expense) => [
      'expense',
      formatDate(expense.occurredAt),
      expense.title,
      categoryName(expense.category),
      expense.payments?.map((payment) => payment.participantName).join(' / ') ?? '',
      expense.shares?.map((share) => share.participantName).join(' / ') ?? '',
      String(expense.totalAmount),
    ])),
    ...((settlement?.balances ?? []).map((balance) => [
      'balance',
      '',
      'personal settlement',
      '',
      balance.participantName,
      balance.netBalance > 0 ? 'receivable' : balance.netBalance < 0 ? 'payable' : 'clear',
      String(balance.netBalance),
    ])),
    ...((settlement?.transfers ?? []).map((transfer) => [
      'transfer',
      '',
      'settlement transfer',
      '',
      transfer.fromParticipantName,
      transfer.toParticipantName,
      String(transfer.amount),
    ])),
    ...((statistics?.categoryStats ?? []).map((stat) => [
      'category',
      '',
      stat.categoryName,
      stat.category,
      '',
      `${stat.percentage.toFixed(1)}%`,
      String(stat.amount),
    ])),
  ];
  const csv = rows.map((row) => row.map(csvCell).join(',')).join('\n');
  const blob = new Blob([`\uFEFF${csv}`], { type: 'text/csv;charset=utf-8' });
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = `${room?.roomCode ?? trip.id}-${trip.name}-settlement.csv`;
  link.click();
  URL.revokeObjectURL(url);
}

function csvCell(value: string) {
  return `"${value.replaceAll('"', '""')}"`;
}

function viewTitle(view: View) {
  const titles: Record<View, string> = { home: '홈', createRoom: '새 방 만들기', joinRoom: '방 입장하기', room: '방 상세', trip: '여행 상세', addExpense: '지출 추가', dashboard: '대시보드', settlement: '정산', statistics: '통계', friends: '친구', admin: '관리' };
  return titles[view];
}
