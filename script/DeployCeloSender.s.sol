// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {CeloSender} from "../src/CeloSender.sol";

/**
 * @title DeployCeloSender
 * @notice Deployment script for CeloSender contract on Celo Sepolia
 * @dev Run with: forge script script/DeployCeloSender.s.sol --rpc-url celo_sepolia --broadcast --verify
 */
contract DeployCeloSender is Script {
    /// @notice Verified Hyperlane Mailbox on Celo Sepolia
    address constant CELO_SEPOLIA_MAILBOX = 0xD0680F80F4f947968206806C2598Cbc5b6FE5b03;

    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console2.log("=== Deploying CeloSender on Celo Sepolia ===");
        console2.log("Deployer:", deployer);
        console2.log("Mailbox:", CELO_SEPOLIA_MAILBOX);

        vm.startBroadcast(deployerPrivateKey);

        CeloSender sender = new CeloSender(CELO_SEPOLIA_MAILBOX);

        vm.stopBroadcast();

        console2.log("CeloSender deployed at:", address(sender));
        console2.log("Local domain:", sender.localDomain());
        console2.log("Target domain (Base Sepolia):", sender.BASE_SEPOLIA_DOMAIN());

        console2.log("\n=== Deployment Complete ===");
        console2.log("Add this to .env:");
        console2.log("CELO_SENDER_ADDRESS=%s", address(sender));
    }
}
