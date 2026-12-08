
// SPDX-License-Identifier:MIT
pragma solidity ^0.8.29;

import "forge-std/Test.sol";
import {HotelBooking} from "../src/HotelBooking.sol";

contract HotelBookingTest is Test {
    HotelBooking hotel ;
     receive() external payable {} 
   
    function setUp () public {
        hotel = new HotelBooking();
    }
    function testRealOwner () public {
        assertEq(hotel.owner(), address(this));
    }
    function testNotOwnerCannotAddRoom () public {
         address random = makeAddr("random");
        vm.prank(random);
        vm.expectRevert("Only For Authorities");
        hotel.Room(1001 , 1 ether);
    }
    function testOnwerAddRoom () public  {
        hotel.Room(1001 , 1 ether);
       (uint256 roomId , uint256 perNight ,,,,,,) = hotel.bookingRoom(0);
       assertEq(roomId , 1001);
       assertEq(perNight , 1 ether);
    }
    function testBookingRoom() public {
        hotel.Room(1001 , 1 ether);

        address guest = makeAddr("guest");
        vm.prank(guest);
        hotel.reserveBooking(1001,1000,1000 + 1 days);
        (,,HotelBooking.BookingStatus status , ,address bookedBy , uint256 checkInTime , uint256 checkOutTime ,)= hotel.bookingRoom(0);

        assertEq( uint256 (status), uint256 (HotelBooking.BookingStatus.Reserved));
        assertEq(bookedBy, guest);
        assertEq(checkInTime , 1000);
        assertEq(checkOutTime, 1000 + 1 days);
        console.log(uint256 (HotelBooking.BookingStatus.Reserved));
        console.log(uint256(HotelBooking.BookingStatus.Paid));


    }
    function testCannotBookReservedRoom () public {
        hotel.Room(1001 , 1 ether);

        address guest1 = makeAddr("guest1");
        vm.prank(guest1);
        hotel.reserveBooking(1001, 1000, 1000 + 1 days );

        address guest2 = makeAddr("guest2");

        (,, HotelBooking.BookingStatus status , , ,  , , ) = hotel.bookingRoom(0);
        
        assertEq(uint256 (status) , uint256(HotelBooking.BookingStatus.Reserved));

        vm.prank(guest2);
        vm.expectRevert("The room is Booked");
        hotel.reserveBooking(1001, 1000, 1000 + 1 days);

    }
    function testBookingReserveRoom () public {
        hotel.Room(1001, 1 ether);
        address guest = makeAddr("guest");
        vm.deal(guest , 10 ether);
        vm.prank(guest);
        hotel.reserveBooking(1001, 1000, 1000 + 2 days);

        vm.prank(guest);
        hotel.roomBooking{ value:2 ether}( 1001);

        (,, HotelBooking.BookingStatus status , , ,  , , ) = hotel.bookingRoom(0);
        assertEq(uint256(status) , uint256(HotelBooking.BookingStatus.Paid));

    }
    function testCancellation() public {
        hotel.Room(1001 , 1 ether);
       
        address guest = makeAddr("guest");
        address guest1 = makeAddr("guest1");
       

        vm.prank(guest);
        hotel.reserveBooking(1001, 1000, 1000 + 1 days);

         (,, HotelBooking.BookingStatus status , ,address bookedBy , uint256 checkInTime   , uint256 checkOutTime, ) = hotel.bookingRoom(0);
        
         assertEq(uint256 (status) , uint256(HotelBooking.BookingStatus.Reserved));
         assertEq (bookedBy , guest );
         assertEq (checkInTime , 1000 );
         assertEq (checkOutTime , 1000 + 1 days);

         vm.deal(guest1 , 10 ether );
         vm.prank (guest1);
         vm.expectRevert("The room is Booked");
         hotel.reserveBooking(1001, 1000, 1000 + 1 days);
         vm.prank(guest1);
         vm.expectRevert("You are not the one who booked this room");
         hotel.cancellation(1001);

         vm.prank(guest);
         uint256 balanceBefore = guest.balance;
         hotel.cancellation(1001);
         uint256 balanceAfter = guest.balance;
         assertEq(balanceBefore , balanceAfter);
         (,, HotelBooking.BookingStatus statusAfter ,,,,,) = hotel.bookingRoom(0);
         assertEq(uint256(statusAfter) , uint256(HotelBooking.BookingStatus.Available));

         
          }
    
    function testCancellationRefund() public {
        hotel.Room(1001, 1 ether);
        address guest = makeAddr("guest");

        vm.deal(guest , 10 ether);
        vm.prank(guest);
        hotel.reserveBooking(1001, 1000, 1000 + 1 days);

        
        vm.prank(guest);
        hotel.roomBooking{value: 1 ether}(1001);
        (,,,,,,, uint256 amountPaid) = hotel.bookingRoom(0);

        uint256 balanceBefore = guest.balance;
        console.log(balanceBefore);

        vm.prank(guest);
        hotel.cancellation(1001);
        uint256 balanceAfter = guest.balance;
        console.log(balanceAfter);
        assertEq(balanceAfter - balanceBefore , amountPaid);
        (,, HotelBooking.BookingStatus statusAfter ,,,,,) = hotel.bookingRoom(0);
         assertEq(uint256(statusAfter) , uint256(HotelBooking.BookingStatus.Available));

         
    }
    function testTheGuessDupilcatePaid () public {
        hotel.Room(1001, 1 ether);
        address guest1 = makeAddr("guest1");
        address guest2 = makeAddr ("guest2");

        vm.deal(guest1 , 10 ether);
        vm.deal(guest2 , 100 ether);

        vm.prank(guest1);
        hotel.reserveBooking(1001, 1000, 1000 + 1 days);
         (,, HotelBooking.BookingStatus status , ,address bookedBy , uint256 checkInTime   , uint256 checkOutTime, ) = hotel.bookingRoom(0);
        
         assertEq(uint256 (status) , uint256(HotelBooking.BookingStatus.Reserved));
         assertEq (bookedBy , guest1 );
         assertEq (checkInTime , 1000 );
         assertEq (checkOutTime , 1000 + 1 days);

         vm.prank(guest2);
         vm.expectRevert("You are not the one who booked this room");
         hotel.roomBooking{value: 1 ether}(1001);
        (,, HotelBooking.BookingStatus statusAfter , , , , , ) = hotel.bookingRoom(0);
        
         assertEq(uint256 (statusAfter) , uint256(HotelBooking.BookingStatus.Reserved));


    }
    function testCheckInAndCheckOutFunction () public {
        hotel.Room(1001, 1 ether);
        address owner = address(this);
        address guest = makeAddr("guest");
        vm.deal(guest, 10 ether);

        vm.prank(guest);
        hotel.reserveBooking(1001,1000 , 1000 + 1 days);
        ( ,, HotelBooking.BookingStatus status , ,  ,  ,  , ) = hotel.bookingRoom(0);
        assertEq(uint256 (status) , uint256(HotelBooking.BookingStatus.Reserved));


        vm.prank(guest);
        hotel.roomBooking{value : 1 ether}(1001);
         ( ,, HotelBooking.BookingStatus statusAfter , , , , , ) = hotel.bookingRoom(0);
        assertEq(uint256 (statusAfter) , uint256(HotelBooking.BookingStatus.Paid));
           
        vm.prank(owner);
        hotel.checkIn(1001);
       ( ,, HotelBooking.BookingStatus statusCheckin , ,  ,  , , ) = hotel.bookingRoom(0);
        assertEq(uint256 (statusCheckin) , uint256(HotelBooking.BookingStatus.CheckIn));

        vm.prank(owner);
        hotel.checkOut(1001);
       ( ,, HotelBooking.BookingStatus statusCheckout , , , , , ) = hotel.bookingRoom(0);
        assertEq(uint256 (statusCheckout) , uint256(HotelBooking.BookingStatus.Available));
    }

   function testWithdrawal() public {
    address owner = address(this);
    address guest = makeAddr("guest");
    hotel.Room(1001, 1 ether);

    vm.deal(guest, 10 ether);
    vm.prank(guest);
    hotel.reserveBooking(1001, 1000, 1000 + 1 days);   

    vm.prank(guest);
    hotel.roomBooking{value: 1 ether}(1001);

    vm.prank(guest);
    vm.expectRevert("Only For Authorities");
    hotel.withdraw();

    uint256 contractBalanceBefore = address(hotel).balance;
    uint256 balanceBefore = owner.balance;
    hotel.withdraw();
    uint256 balanceAfter = owner.balance;

    assertEq(balanceAfter - balanceBefore, contractBalanceBefore);
    assertEq(address(hotel).balance, 0);
}
function testCannotAddDuplicateRoom() public {
    hotel.Room(1001, 1 ether);
    vm.expectRevert("Room already exists");
    hotel.Room(1001, 1 ether);
}

}
