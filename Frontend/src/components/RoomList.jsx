import { ethers } from "ethers";
import { STATUS, fmtDate, short } from "../helpers";

export default function RoomList({ rooms }) {
  if (rooms.length === 0) return <p>No rooms yet. The owner needs to add one.</p>;

  return (
    <section>
      <h2>Rooms</h2>
      <div className="grid">
        {rooms.map((r) => {
          const s = Number(r.status);
          const active = s >= 1 && s <= 3; 
          return (
            <article className="card" key={r.roomId.toString()}>
              <div className="card-top">
                <h3>Room {r.roomId.toString()}</h3>
                <span className={`badge s${s}`}>{STATUS[s]}</span>
              </div>
              <p className="price">
                {ethers.formatEther(r.roomPerNight)} ETH <small>per night</small>
              </p>
              {active && (
                <p className="stay">
                  {fmtDate(r.checkIndate)} to {fmtDate(r.checkOutdate)}
                  <br />
                  <small>Guest {short(r.bookedBy)}</small>
                </p>
              )}
            </article>
          );
        })}
      </div>
    </section>
  );
}