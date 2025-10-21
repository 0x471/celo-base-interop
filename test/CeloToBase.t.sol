// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Test} from "forge-std/Test.sol";
import {console2} from "forge-std/console2.sol";
import {CeloSender} from "../src/CeloSender.sol";
import {BaseReceiver} from "../src/BaseReceiver.sol";
import {IMailbox} from "@hyperlane-xyz/core/contracts/interfaces/IMailbox.sol";
import {IInterchainSecurityModule} from "@hyperlane-xyz/core/contracts/interfaces/IInterchainSecurityModule.sol";
import {TypeCasts} from "@hyperlane-xyz/core/contracts/libs/TypeCasts.sol";

/**
 * @title CeloToBaseTest
 * @notice Tests for Celo -> Base cross-chain messaging
 */
contract CeloToBaseTest is Test {
    using TypeCasts for address;

    CeloSender public celoSender;
    BaseReceiver public baseReceiver;

    address public mockCeloMailbox;
    address public mockBaseMailbox;

    address public owner = address(this);
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    uint32 constant CELO_SEPOLIA_DOMAIN = 11142220;
    uint32 constant BASE_SEPOLIA_DOMAIN = 84532;

    event MessageDispatched(
        bytes32 indexed messageId,
        address indexed recipient,
        bytes message
    );

    event MessageReceived(
        bytes32 indexed messageId,
        uint32 indexed origin,
        bytes32 indexed sender,
        bytes message
    );

    function setUp() public {
        // Deploy mock mailboxes
        mockCeloMailbox = address(new MockMailbox(CELO_SEPOLIA_DOMAIN));
        mockBaseMailbox = address(new MockMailbox(BASE_SEPOLIA_DOMAIN));

        // Deploy contracts
        celoSender = new CeloSender(mockCeloMailbox);
        baseReceiver = new BaseReceiver(mockBaseMailbox);

        vm.label(mockCeloMailbox, "CeloMailbox");
        vm.label(mockBaseMailbox, "BaseMailbox");
        vm.label(address(celoSender), "CeloSender");
        vm.label(address(baseReceiver), "BaseReceiver");
    }

    // ============ CeloSender Tests ============

    function test_CeloSender_Deployment() public {
        assertEq(address(celoSender.MAILBOX()), mockCeloMailbox);
        assertEq(celoSender.BASE_SEPOLIA_DOMAIN(), BASE_SEPOLIA_DOMAIN);
        assertEq(celoSender.localDomain(), CELO_SEPOLIA_DOMAIN);
    }

    function test_CeloSender_SendToBase() public {
        bytes memory message = "Hello Base from Celo!";

        vm.expectEmit(true, true, false, true);
        emit MessageDispatched(bytes32(uint256(1)), address(baseReceiver), message);

        bytes32 messageId = celoSender.sendToBase(address(baseReceiver), message);

        assertEq(messageId, bytes32(uint256(1)));
    }

    function test_CeloSender_SendStringToBase() public {
        string memory message = "Hello Base!";

        bytes32 messageId = celoSender.sendStringToBase(address(baseReceiver), message);

        assertEq(messageId, bytes32(uint256(1)));
    }

    function test_CeloSender_RevertZeroAddress() public {
        bytes memory message = "test";

        vm.expectRevert(CeloSender.ZeroAddressRecipient.selector);
        celoSender.sendToBase(address(0), message);
    }

    function test_CeloSender_RevertEmptyMessage() public {
        bytes memory emptyMessage = "";

        vm.expectRevert(CeloSender.EmptyMessage.selector);
        celoSender.sendToBase(address(baseReceiver), emptyMessage);
    }

    function testFuzz_CeloSender_SendToBase(address recipient, bytes calldata message) public {
        vm.assume(recipient != address(0));
        vm.assume(message.length > 0);
        vm.assume(message.length < 10000);

        bytes32 messageId = celoSender.sendToBase(recipient, message);
        assertTrue(messageId != bytes32(0));
    }

    // ============ BaseReceiver Tests ============

    function test_BaseReceiver_Deployment() public {
        assertEq(address(baseReceiver.MAILBOX()), mockBaseMailbox);
        assertEq(baseReceiver.CELO_SEPOLIA_DOMAIN(), CELO_SEPOLIA_DOMAIN);
        assertEq(baseReceiver.localDomain(), BASE_SEPOLIA_DOMAIN);
        assertEq(baseReceiver.messageCount(), 0);
        assertFalse(baseReceiver.enforceTrustedSenders());
    }

    function test_BaseReceiver_HandleMessage() public {
        bytes memory message = "Hello from Celo!";
        bytes32 sender = address(celoSender).addressToBytes32();

        // Simulate mailbox calling handle
        vm.prank(mockBaseMailbox);
        baseReceiver.handle(CELO_SEPOLIA_DOMAIN, sender, message);

        assertEq(baseReceiver.messageCount(), 1);
    }

    function test_BaseReceiver_RevertNotMailbox() public {
        bytes memory message = "test";
        bytes32 sender = address(celoSender).addressToBytes32();

        vm.expectRevert(BaseReceiver.NotMailbox.selector);
        baseReceiver.handle(CELO_SEPOLIA_DOMAIN, sender, message);
    }

    function test_BaseReceiver_RevertInvalidOrigin() public {
        bytes memory message = "test";
        bytes32 sender = address(celoSender).addressToBytes32();
        uint32 wrongOrigin = 12345;

        vm.prank(mockBaseMailbox);
        vm.expectRevert(
            abi.encodeWithSelector(
                BaseReceiver.InvalidOrigin.selector,
                wrongOrigin,
                CELO_SEPOLIA_DOMAIN
            )
        );
        baseReceiver.handle(wrongOrigin, sender, message);
    }

    function test_BaseReceiver_TrustedSenders() public {
        // Add trusted sender
        baseReceiver.addTrustedSender(alice);
        assertTrue(baseReceiver.isTrustedSender(alice));

        // Enable enforcement
        baseReceiver.setTrustedSenderEnforcement(true);
        assertTrue(baseReceiver.enforceTrustedSenders());

        // Message from trusted sender should work
        bytes memory message = "Trusted message";
        vm.prank(mockBaseMailbox);
        baseReceiver.handle(CELO_SEPOLIA_DOMAIN, alice.addressToBytes32(), message);
        assertEq(baseReceiver.messageCount(), 1);

        // Message from untrusted sender should fail
        vm.prank(mockBaseMailbox);
        vm.expectRevert(abi.encodeWithSelector(BaseReceiver.UntrustedSender.selector, bob.addressToBytes32()));
        baseReceiver.handle(CELO_SEPOLIA_DOMAIN, bob.addressToBytes32(), message);
    }

    function test_BaseReceiver_RemoveTrustedSender() public {
        baseReceiver.addTrustedSender(alice);
        assertTrue(baseReceiver.isTrustedSender(alice));

        baseReceiver.removeTrustedSender(alice);
        assertFalse(baseReceiver.isTrustedSender(alice));
    }

    function test_BaseReceiver_GetMessage() public {
        bytes memory message = "Test message";
        bytes32 sender = address(celoSender).addressToBytes32();

        vm.prank(mockBaseMailbox);
        baseReceiver.handle(CELO_SEPOLIA_DOMAIN, sender, message);

        bytes32 messageId = keccak256(abi.encodePacked(CELO_SEPOLIA_DOMAIN, sender, uint256(0), message));

        BaseReceiver.ReceivedMessage memory received = baseReceiver.getMessage(messageId);
        assertEq(received.origin, CELO_SEPOLIA_DOMAIN);
        assertEq(received.sender, sender);
        assertEq(received.message, message);
        assertTrue(received.exists);
    }

    function test_BaseReceiver_GetMessageAsString() public {
        string memory originalMessage = "Hello Base!";
        bytes memory message = bytes(originalMessage);
        bytes32 sender = address(celoSender).addressToBytes32();

        vm.prank(mockBaseMailbox);
        baseReceiver.handle(CELO_SEPOLIA_DOMAIN, sender, message);

        bytes32 messageId = keccak256(abi.encodePacked(CELO_SEPOLIA_DOMAIN, sender, uint256(0), message));

        string memory decoded = baseReceiver.getMessageAsString(messageId);
        assertEq(decoded, originalMessage);
    }

    function test_BaseReceiver_GetSenderAddress() public {
        bytes memory message = "test";

        vm.prank(mockBaseMailbox);
        baseReceiver.handle(CELO_SEPOLIA_DOMAIN, alice.addressToBytes32(), message);

        bytes32 messageId = keccak256(abi.encodePacked(CELO_SEPOLIA_DOMAIN, alice.addressToBytes32(), uint256(0), message));

        address senderAddr = baseReceiver.getSenderAddress(messageId);
        assertEq(senderAddr, alice);
    }

    // ============ Integration Tests ============

    function test_Integration_CeloToBaseFlow() public {
        bytes memory message = "Cross-chain message from Celo to Base";

        // Step 1: Send from Celo
        bytes32 messageId = celoSender.sendToBase(address(baseReceiver), message);
        assertEq(messageId, bytes32(uint256(1)));

        // Step 2: Simulate Hyperlane delivery to Base
        bytes32 sender = address(celoSender).addressToBytes32();
        vm.prank(mockBaseMailbox);
        baseReceiver.handle(CELO_SEPOLIA_DOMAIN, sender, message);

        // Step 3: Verify message received
        assertEq(baseReceiver.messageCount(), 1);

        bytes32 receivedMsgId = keccak256(
            abi.encodePacked(CELO_SEPOLIA_DOMAIN, sender, uint256(0), message)
        );

        BaseReceiver.ReceivedMessage memory received = baseReceiver.getMessage(receivedMsgId);
        assertEq(received.message, message);
        assertTrue(received.exists);
    }

    function testFuzz_Integration_MultipleMessages(uint8 count) public {
        vm.assume(count > 0 && count < 20);

        for (uint256 i = 0; i < count; i++) {
            bytes memory message = abi.encodePacked("Message #", i);

            // Send from Celo
            celoSender.sendToBase(address(baseReceiver), message);

            // Deliver to Base
            vm.prank(mockBaseMailbox);
            baseReceiver.handle(
                CELO_SEPOLIA_DOMAIN,
                address(celoSender).addressToBytes32(),
                message
            );
        }

        assertEq(baseReceiver.messageCount(), count);
    }
}

// ============ Mock Contracts ============

contract MockMailbox is IMailbox {
    uint32 public immutable _localDomain;
    uint32 private _messageCount;
    mapping(bytes32 => bool) private _delivered;

    constructor(uint32 domain) {
        _localDomain = domain;
    }

    function localDomain() external view returns (uint32) {
        return _localDomain;
    }

    function dispatch(
        uint32,
        bytes32,
        bytes calldata
    ) external returns (bytes32) {
        _messageCount++;
        return bytes32(uint256(_messageCount));
    }

    function delivered(bytes32 messageId) external view returns (bool) {
        return _delivered[messageId];
    }

    function defaultIsm() external pure returns (IInterchainSecurityModule) {
        return IInterchainSecurityModule(address(0));
    }

    function process(bytes calldata, bytes calldata) external pure {
        revert("Not implemented");
    }

    function count() external view returns (uint32) {
        return _messageCount;
    }

    function root() external pure returns (bytes32) {
        return bytes32(0);
    }

    function latestCheckpoint() external pure returns (bytes32, uint32) {
        return (bytes32(0), 0);
    }

    function recipientIsm(address) external pure returns (IInterchainSecurityModule) {
        return IInterchainSecurityModule(address(0));
    }
}
