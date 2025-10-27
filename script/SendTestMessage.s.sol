// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {CeloSender} from "../src/CeloSender.sol";

/**
 * @title SendTestMessage
 * @notice Send a test message from Celo to Base
 */
contract SendTestMessage is Script {
    function run() external {
        address celoSenderAddress = vm.envAddress("CELO_SENDER_ADDRESS");
        address baseReceiverAddress = vm.envAddress("BASE_RECEIVER_ADDRESS");
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        console2.log("=== Sending Test Message ===");
        console2.log("CeloSender:", celoSenderAddress);
        console2.log("BaseReceiver:", baseReceiverAddress);

        CeloSender sender = CeloSender(payable(celoSenderAddress));

        string memory message = "Hello Base from Celo! This is a mainnet cross-chain message via Hyperlane!";

        vm.startBroadcast(deployerPrivateKey);

        // Send with 1 CELO to cover Hyperlane mainnet fees (much higher than testnet!)
        bytes32 messageId = sender.sendStringToBase{value: 1 ether}(
            baseReceiverAddress,
            message
        );

        vm.stopBroadcast();

        console2.log("\n=== Message Sent Successfully ===");
        console2.log("Message ID:", vm.toString(messageId));
        console2.log("Message:", message);
        console2.log("\nTrack your message at:");
        console2.log("https://explorer.hyperlane.xyz/message/%s", vm.toString(messageId));
    }
}
