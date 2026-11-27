// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {ShopCredit} from "../src/ShopCredit.sol";

contract DeployShopCredit is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);

        ShopCredit credit = new ShopCredit();
        console.log("ShopCredit deployed at:", address(credit));

        vm.stopBroadcast();
    }
}
