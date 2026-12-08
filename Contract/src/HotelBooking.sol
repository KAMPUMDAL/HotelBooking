// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

contract HotelBooking{
    event booking(address indexed guest , uint256 indexed roomId , uint256 amount  );
    event cancelling(address indexed guest, uint256 indexed when , uint256 refundAmount);
    enum BookingStatus{
       Available,
       Reserved,
       Paid,
       CheckIn,
       CheckOut,
       Canceled
    }
    struct BookingRoom{
        uint256 roomId;
        uint256 roomPerNight;
        BookingStatus status;
        uint256 bookedAt;
        address bookedBy; 
        uint256 checkIndate;
        uint256 checkOutdate;
        uint256 amountPaid;

    }
    BookingRoom[] public bookingRoom;
    mapping(uint256=>uint256) roomNumber;
    mapping(uint256=> bool)roomExisted;
    uint256 public price;
    address public owner;
    uint256 constant CANCELLED_WINDOW = 300;

    constructor () {
        owner = msg.sender;
    }
    modifier onlyOwner(){
     require(owner == msg.sender , "Only For Authorities");
     _;
    }
    modifier roomMustExist(uint256 _roomId) {
    require(roomExisted[_roomId] == true, "The room number is invalid");
    _;
}
    function Room(uint256 _room ,uint256 _price) public onlyOwner {
         require(!roomExisted[_room], "Room already exists");
        bookingRoom.push(BookingRoom(_room ,_price,BookingStatus.Available , 0 , address(0),0,0 ,0));
        roomNumber[_room] = bookingRoom.length -1;
        roomExisted[_room] = true;

    }
    function checkRoom() public view returns(BookingRoom[] memory){
        return bookingRoom;

    }
    function roomBooking (uint256 _roomId) public payable {

           

        if ( roomExisted[_roomId] == true){
        
            
              uint256 index = roomNumber[_roomId];
              BookingRoom storage room = bookingRoom[index] ;
              uint256 nights = (room.checkOutdate - room.checkIndate)/ 1 days;
               uint256 amount = nights * room.roomPerNight ;
               require (msg.value == amount ,"The amount should be 100 wei");
              require (room.status == BookingStatus.Reserved , "This room is booked");
              room.status = BookingStatus.Paid;
               room.bookedAt = block.timestamp;
              require (room.bookedBy == msg.sender, "You are not the one who booked this room");
                room.amountPaid = amount;
              emit booking (msg.sender, _roomId , amount);
            }
            
            
        
        else {
           revert ( "the room number is invalid");
        }
         }
         function cancellation (uint256 _roomId) public {
            require (roomExisted[_roomId] == true ,"The room number is invalid!");
            uint256 index = roomNumber[_roomId];
            BookingRoom storage room = bookingRoom[index];

            require (room.status == BookingStatus.Paid || room.status == BookingStatus.Reserved, "The room is not booked yet");
            require (room.bookedBy == msg.sender ,"You are not the one who booked this room");
            require (block.timestamp - room.bookedAt <= CANCELLED_WINDOW,"Cancellation period was passed");
            bool wasPaid = (room.status == BookingStatus.Paid);
             room.status = BookingStatus.Available;
             room.bookedBy = address(0);


            if(wasPaid){
            (bool success,)= payable(msg.sender).call{value : room.amountPaid}("");
            require(success , "Sending refund is failed");
            }
            emit cancelling(msg.sender , block.timestamp , wasPaid ? 1 ether :0);
         }
         function getBalance()public view returns(uint256){
            return address(this).balance;
         }
         function withdraw() public payable onlyOwner {
             uint256 balance = address(this).balance;
            (bool success, ) = payable(owner).call{value:balance}("");
            require (success , "Collecting fee failed");

         }
         function reserveBooking(uint256 _roomId ,uint256 _checkIndate , uint256 _checkOutdate) public {
            if (roomExisted[_roomId]== true){
             uint256 index = roomNumber[_roomId];
             BookingRoom storage room = bookingRoom[index];
             require (room.status == BookingStatus.Available,"The room is Booked");
             require (_checkOutdate> _checkIndate , "Invalid date please choose the valid date");
            require (_checkOutdate - _checkIndate >= 1 days , "The minimum is one day ");
             room.status = BookingStatus.Reserved;
             room.bookedBy = msg.sender;
             room.bookedAt = block.timestamp;  
             room.checkIndate = _checkIndate;
             room.checkOutdate = _checkOutdate;


            }
         }
         function checkIn(uint256 _roomId) public onlyOwner roomMustExist(_roomId) {
                uint256 index = roomNumber[_roomId];
                BookingRoom storage room = bookingRoom[index];
                require(room.status == BookingStatus.Paid , "The room is not paid yet");
                room.status = BookingStatus.CheckIn;
                room.bookedAt = block.timestamp;
                room.bookedBy = msg.sender;
              
         }
          function checkOut(uint256 _roomId) public onlyOwner roomMustExist(_roomId) {
            uint256 index = roomNumber[_roomId];
            BookingRoom storage room = bookingRoom[index];
            require(room.status == BookingStatus.CheckIn,"The customer hasn't check-in yet");
            room.status = BookingStatus.Available;
        
            
          }


         receive () external payable{
         revert ("Please click the roomBooking to book a room");
         }
          fallback() external payable {
         revert ("Please click the roomBooking to book a room");
         }

         
    }


