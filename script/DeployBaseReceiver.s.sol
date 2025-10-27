// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {BaseReceiver} from "../src/BaseReceiver.sol";

/**
 * @title DeployBaseReceiver
 * @notice Deployment script for BaseReceiver contract on Base Mainnet
 * @dev Run with: forge script script/DeployBaseReceiver.s.sol --rpc-url base --broadcast --verify
 */
contract DeployBaseReceiver is Script {
    /// @notice Verified Hyperlane Mailbox on Base Mainnet
    address constant BASE_MAILBOX = 0xeA87ae93Fa0019a82A727bfd3eBd1cFCa8f64f1D;

    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console2.log("=== Deploying BaseReceiver on Base Mainnet ===");
        console2.log("Deployer:", deployer);
        console2.log("Mailbox:", BASE_MAILBOX);

        vm.startBroadcast(deployerPrivateKey);

        BaseReceiver receiver = new BaseReceiver(BASE_MAILBOX);

        vm.stopBroadcast();

        console2.log("BaseReceiver deployed at:", address(receiver));
        console2.log("Local domain:", receiver.localDomain());
        console2.log("Expected origin (Celo):", receiver.CELO_DOMAIN());
        console2.log("Trusted sender enforcement:", receiver.enforceTrustedSenders());

        console2.log("\n=== Deployment Complete ===");
        console2.log("Add this to .env:");
        console2.log("BASE_RECEIVER_ADDRESS=%s", address(receiver));
    }
}
