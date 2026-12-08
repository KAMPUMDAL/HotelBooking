export const CONTRACT_ADDRESS = "0x6fAd11D02654E2f2BdDE4C468E22B3a2481B12D4";

export const CONTRACT_ABI = [
  "function owner() view returns (address)",
  "function getBalance() view returns (uint256)",
  "function checkRoom() view returns (tuple(uint256 roomId, uint256 roomPerNight, uint8 status, uint256 bookedAt, address bookedBy, uint256 checkIndate, uint256 checkOutdate, uint256 amountPaid)[])",
  "function Room(uint256 _room, uint256 _price)",
  "function reserveBooking(uint256 _roomId, uint256 _checkIndate, uint256 _checkOutdate)",
  "function roomBooking(uint256 _roomId) payable",
  "function cancellation(uint256 _roomId)",
  "function checkIn(uint256 _roomId)",
  "function checkOut(uint256 _roomId)",
  "function withdraw() payable",
];