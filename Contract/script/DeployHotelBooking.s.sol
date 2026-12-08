// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {Script} from "forge-std/Script.sol";
import {HotelBooking} from "../src/HotelBooking.sol";

contract DeployHotelBooking is Script {
    function run() external returns (HotelBooking) {
        vm.startBroadcast();
        HotelBooking hotel = new HotelBooking();
        vm.stopBroadcast();
        return hotel;
    }
}