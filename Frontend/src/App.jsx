import { useState, useEffect } from "react";
import { ethers } from "ethers";
import { CONTRACT_ADDRESS, CONTRACT_ABI } from "./contract";
import { short } from "./helpers";
import RoomList from "./components/RoomList";
import AdminPanel from "./components/AdminPanel";
import CustomerPanel from "./components/CustomerPanel";
import "./App.css";

const SEPOLIA = 11155111n;

export default function App() {
  const [account, setAccount] = useState("");
  const [contract, setContract] = useState(null);
  const [isAdmin, setIsAdmin] = useState(false);
  const [rooms, setRooms] = useState([]);
  const [error, setError] = useState("");
  const [wrongNetwork, setWrongNetwork] = useState(false);

  // The READ pattern: ask the contract, store the answer in state.
  async function loadRooms(c = contract) {
    setRooms(await c.checkRoom());
  }

  async function connectWallet() {
    if (!window.ethereum) return setError("Install MetaMask to continue.");
    try {
      const provider = new ethers.BrowserProvider(window.ethereum);
      await provider.send("eth_requestAccounts", []);
      const network = await provider.getNetwork();
if (network.chainId !== SEPOLIA) {
  setWrongNetwork(true);
  return setError("Wrong network. Switch MetaMask to Sepolia.");
}
      const signer = await provider.getSigner(); // the wallet that signs transactions
      const c = new ethers.Contract(CONTRACT_ADDRESS, CONTRACT_ABI, signer);
      const addr = await signer.getAddress();
      const owner = await c.owner();

      setContract(c);
      setAccount(addr);
      setIsAdmin(addr.toLowerCase() === owner.toLowerCase());
      setError("");
      await loadRooms(c);
    } catch (e) {
      setError(e.shortMessage || e.message);
    }
  }
  async function switchToSepolia() {
  try {
    await window.ethereum.request({
      method: "wallet_switchEthereumChain",
      params: [{ chainId: "0xaa36a7" }], // 11155111 in hex
    });
  } catch (e) {
    setError(e.shortMessage || e.message);
  }
}

  useEffect(() => {
    if (!window.ethereum) return;
    window.ethereum.on("accountsChanged", () => window.location.reload());
    window.ethereum.on("chainChanged", () => window.location.reload());
  }, []);

  return (
    <main>
      <header>
        <h1>Hotel Booking</h1>
        <button onClick={connectWallet} disabled={!!account}>
          {account ? short(account) : "Connect wallet"}
        </button>
      </header>
      {error && <p className="error">{error}</p>}
      {wrongNetwork && <button onClick={switchToSepolia}>Switch to Sepolia</button>}

      {!contract && <p>Connect your wallet on Sepolia to see rooms.</p>}

      {contract && (
        <>
          <RoomList rooms={rooms} />
          {isAdmin ? (
            <AdminPanel contract={contract} onDone={loadRooms} />
          ) : (
            <CustomerPanel contract={contract} rooms={rooms} onDone={loadRooms} />
          )}
        </>
      )}
    </main>
  );
}