import { useState } from "react";
import { ethers } from "ethers";
import { runTx, toTimestamp } from "../helpers";

export default function CustomerPanel({ contract, rooms, onDone }) {
  const [roomId, setRoomId] = useState("");
  const [checkIn, setCheckIn] = useState("");
  const [checkOut, setCheckOut] = useState("");
  const [msg, setMsg] = useState("");

  async function act(action) {
    if (await runTx(setMsg, action)) onDone();
  }
  function amountDue() {
    const room = rooms.find((r) => r.roomId.toString() === roomId);
    if (!room || Number(room.status) !== 1) return null;
    const nights = (room.checkOutdate - room.checkIndate) / 86400n;
    return nights * room.roomPerNight;
  }

  async function pay() {
    const due = amountDue();
    if (due === null) return setMsg("Reserve this room first, then pay.");
    act(() => contract.roomBooking(roomId, { value: due }));
  }

  const due = amountDue();

  return (
    <section>
      <h2>Book a room</h2>
      <div className="row">
        <input placeholder="Room number" value={roomId} onChange={(e) => setRoomId(e.target.value)} />
        <label>Check-in <input type="date" value={checkIn} onChange={(e) => setCheckIn(e.target.value)} /></label>
        <label>Check-out <input type="date" value={checkOut} onChange={(e) => setCheckOut(e.target.value)} /></label>
      </div>
      <div className="row">
        <button onClick={() => act(() => contract.reserveBooking(roomId, toTimestamp(checkIn), toTimestamp(checkOut)))}>
          1. Reserve
        </button>
        <button onClick={pay}>2. Pay{due !== null ? ` ${ethers.formatEther(due)} ETH` : ""}</button>
        <button onClick={() => act(() => contract.cancellation(roomId))}>Cancel booking</button>
      </div>
      <p className="hint">Stays are at least 1 night. Cancel within 5 minutes of reserving or paying.</p>
      <p className="msg">{msg}</p>
    </section>
  );
}