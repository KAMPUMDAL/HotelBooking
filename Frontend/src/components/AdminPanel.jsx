import { useState, useEffect } from "react";
import { ethers } from "ethers";
import { runTx } from "../helpers";

export default function AdminPanel({ contract, onDone }) {
  const [roomId, setRoomId] = useState("");
  const [price, setPrice] = useState("");
  const [balance, setBalance] = useState("0");
  const [msg, setMsg] = useState("");

  async function loadBalance() {
    setBalance(ethers.formatEther(await contract.getBalance()));
  }
  useEffect(() => { loadBalance(); }, []);

  async function act(action) {
    if (await runTx(setMsg, action)) { onDone(); loadBalance(); }
  }

  return (
    <section>
      <h2>Owner dashboard</h2>
      <p>Held in contract: <strong>{balance} ETH</strong></p>

      <div className="row">
        <input placeholder="Room number" value={roomId} onChange={(e) => setRoomId(e.target.value)} />
        <input placeholder="Price per night (ETH)" value={price} onChange={(e) => setPrice(e.target.value)} />
      </div>
      <div className="row">
        <button onClick={() => act(() => contract.Room(roomId, ethers.parseEther(price)))}>Add room</button>
        <button onClick={() => act(() => contract.checkIn(roomId))}>Check in</button>
        <button onClick={() => act(() => contract.checkOut(roomId))}>Check out</button>
        <button onClick={() => act(() => contract.withdraw())}>Withdraw earnings</button>
      </div>
      <p className="msg">{msg}</p>
    </section>
    //Today is 12.5.2026 . I ran a command and for plan for tomorrow. Tomorrow I will read all codes again and run command line.
  );

}