# Celo -> Base Hyperlane Interoperability

Cross-chain messaging from Celo Sepolia to Base Sepolia using Hyperlane V3.

## Deployed Contracts

### Celo Sepolia (Chain ID: 11142220)
- **CeloSender**: `0x1b2BD8a0D259DFf9fBB65Fd6B4483137724A6eae`
- **Mailbox**: `0xD0680F80F4f947968206806C2598Cbc5b6FE5b03`

### Base Sepolia (Chain ID: 84532)
- **BaseReceiver**: `0xC12e43b15213e25d3E3C3B26711B3e187FcE3f25`
- **Mailbox**: `0x6966b0E55883d49BFB24539356a2f8A673E02039`

## Setup

```bash
# Install dependencies
forge install

# Copy environment file and configure
cp .env.example .env
# Add your PRIVATE_KEY to .env
```

## Usage

### Send Cross-Chain Message

```bash
cast send 0x1b2BD8a0D259DFf9fBB65Fd6B4483137724A6eae \
  "sendStringToBase(address,string)" \
  0xC12e43b15213e25d3E3C3B26711B3e187FcE3f25 \
  "Hello from Celo!" \
  --value 0.001ether \
  --rpc-url https://forno.celo-sepolia.celo-testnet.org \
  --private-key $PRIVATE_KEY
```

### Run Tests

```bash
forge test -vv
```

## Architecture

**CeloSender.sol** - Sends messages from Celo to Base via Hyperlane mailbox. Includes `receive()` to accept gas refunds from hooks.

**BaseReceiver.sol** - Receives messages from Celo on Base. Implements `IMessageRecipient.handle()`.

**IMailboxV3.sol** - Interface for Hyperlane V3 Mailbox with payable dispatch.

## Successful Transaction

- **TX Hash**: `0xd10c0415449c29eaa54b34b1139dcb52ea8d6fa5e494d31a09f68cea700f6158`
- **Message ID**: `0x125aec172a79ac7d6ff4a0028150624d17a60e00271bf8008c0d239ef8656a76`
- **Explorer**: https://explorer.hyperlane.xyz/message/0x125aec172a79ac7d6ff4a0028150624d17a60e00271bf8008c0d239ef8656a76

## Resources

- [Hyperlane Docs](https://docs.hyperlane.xyz)
- [Celo Sepolia Explorer](https://sepolia.celoscan.io)
- [Base Sepolia Explorer](https://sepolia.basescan.org)
