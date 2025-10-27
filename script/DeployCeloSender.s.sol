// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {CeloSender} from "../src/CeloSender.sol";

/**
 * @title DeployCeloSender
 * @notice Deployment script for CeloSender contract on Celo Mainnet
 * @dev Run with: forge script script/DeployCeloSender.s.sol --rpc-url celo --broadcast --verify
 */
contract DeployCeloSender is Script {
    /// @notice Verified Hyperlane Mailbox on Celo Mainnet
    address constant CELO_MAILBOX = 0x50da3B3907A08a24fe4999F4Dcf337E8dC7954bb;

    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console2.log("=== Deploying CeloSender on Celo Mainnet ===");
        console2.log("Deployer:", deployer);
        console2.log("Mailbox:", CELO_MAILBOX);

        vm.startBroadcast(deployerPrivateKey);

        CeloSender sender = new CeloSender(CELO_MAILBOX);

        vm.stopBroadcast();

        console2.log("CeloSender deployed at:", address(sender));
        console2.log("Local domain:", sender.localDomain());
        console2.log("Target domain (Base):", sender.BASE_DOMAIN());

        console2.log("\n=== Deployment Complete ===");
        console2.log("Add this to .env:");
        console2.log("CELO_SENDER_ADDRESS=%s", address(sender));
    }
}
