// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {BaseReceiver} from "../src/BaseReceiver.sol";

/**
 * @title DeployBaseReceiver
 * @notice Deployment script for BaseReceiver contract on Base Sepolia
 * @dev Run with: forge script script/DeployBaseReceiver.s.sol --rpc-url base_sepolia --broadcast --verify
 */
contract DeployBaseReceiver is Script {
    /// @notice Verified Hyperlane Mailbox on Base Sepolia
    address constant BASE_SEPOLIA_MAILBOX = 0x6966b0E55883d49BFB24539356a2f8A673E02039;

    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console2.log("=== Deploying BaseReceiver on Base Sepolia ===");
        console2.log("Deployer:", deployer);
        console2.log("Mailbox:", BASE_SEPOLIA_MAILBOX);

        vm.startBroadcast(deployerPrivateKey);

        BaseReceiver receiver = new BaseReceiver(BASE_SEPOLIA_MAILBOX);

        vm.stopBroadcast();

        console2.log("BaseReceiver deployed at:", address(receiver));
        console2.log("Local domain:", receiver.localDomain());
        console2.log("Expected origin (Celo Sepolia):", receiver.CELO_SEPOLIA_DOMAIN());
        console2.log("Trusted sender enforcement:", receiver.enforceTrustedSenders());

        console2.log("\n=== Deployment Complete ===");
        console2.log("Add this to .env:");
        console2.log("BASE_RECEIVER_ADDRESS=%s", address(receiver));
    }
}
