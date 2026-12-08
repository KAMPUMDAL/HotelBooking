export const STATUS = ["Available", "Reserved", "Paid", "Checked in", "Checked out", "Canceled"];
export const toTimestamp = (dateString) => Math.floor(new Date(dateString).getTime() / 1000);
export const fmtDate = (ts) => new Date(Number(ts) * 1000).toLocaleDateString();
export const short = (addr) => addr.slice(0, 6) + "..." + addr.slice(-4);

export async function runTx(setMsg, action) {
  try {
    setMsg("Confirm in MetaMask...");
    const tx = await action();
    setMsg("Waiting for Sepolia to confirm...");
    await tx.wait();
    setMsg("Done.");
    return true;
  } catch (e) {
    setMsg("Failed: " + (e.reason || e.shortMessage || e.message));
    return false;
  }
} 