# Web3 Token Starter Kit (Pilot)

A minimal ERC-20 pilot plus a working demo of **crypto-agile signature verification**, the pattern that lets a contract move to post-quantum signatures without a migration.

Built on **Hardhat 3**, **OpenZeppelin Contracts 5** and **viem**. Use it to learn, prototype or validate an idea. When you're ready to launch, [Blockchain App Factory](https://www.blockchainappfactory.com/) builds the production version.

[![CI](https://github.com/blockchainappfactory/web3-token-starter-kit/actions/workflows/ci.yml/badge.svg)](https://github.com/blockchainappfactory/web3-token-starter-kit/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## What's in the pilot

```
contracts/
├── StarterToken.sol              # capped ERC-20, owner-only minting
├── AgileVerifierDemo.sol         # crypto-agility proof of concept
└── verifiers/
    ├── ISignatureVerifier.sol    # scheme-agnostic interface
    └── ECDSAVerifier.sol         # default secp256k1 verifier
test/
└── StarterToken.t.sol            # Solidity tests
ignition/modules/StarterToken.ts  # local deployment
```

## Quick start

Requires Node.js 22+.

```bash
git clone https://github.com/blockchainappfactory/web3-token-starter-kit.git
cd web3-token-starter-kit
npm install

npm run build          # compile
npm test               # 5 passing
npm run deploy:local   # deploy to an in-memory Hardhat network
```

---

## Crypto agility in one picture

Most contracts hard-code ECDSA. If ECDSA ever needs replacing, because of quantum computers or a new attack, they need a migration.

`AgileVerifierDemo` never checks signatures itself. It asks a verifier:

```solidity
interface ISignatureVerifier {
    function scheme() external view returns (string memory);
    function verify(bytes calldata signerKey, bytes32 digest, bytes calldata signature)
        external view returns (bool);
}
```

Swap the verifier and the contract speaks a new signature scheme:

```solidity
demo.setVerifier(postQuantumVerifier, newPublicKey);
```

`test_SwapFromECDSAToPostQuantum` shows the swap end to end with a mock post-quantum verifier. Real ML-DSA or Falcon verifiers depend on your chain's support. See the [Quantum-Safe Crypto Tracker](https://github.com/blockchainappfactory/quantum-safe-crypto-tracker) for which chains ship it and when.

---

## Pilot vs. production

This repo is intentionally minimal. A real launch needs much more:

| | Pilot (this repo) | Production build by BAF |
| --- | :---: | :---: |
| Capped ERC-20 | ✅ | ✅ |
| Crypto-agility demo | ✅ | ✅ |
| Crypto agility wired into token flows (mints, claims, admin actions) | | ✅ |
| Pause, permits (EIP-2612), role separation, multisig admin | | ✅ |
| Signed mints, airdrops, vesting, staking | | ✅ |
| Testnet and mainnet deployment across EVM chains, Solana and more | | ✅ |
| Post-quantum readiness review and migration plan | | ✅ |
| Wallet, dashboard and launchpad integration | | ✅ |
| Third-party security audit coordination | | ✅ |
| Token launch, listing and community growth | | ✅ |

**Planning a launch?** [Talk to Blockchain App Factory](https://www.blockchainappfactory.com/). We've built Web3 products since 2013, including 800+ projects and 90+ token launches.

---

## Security

This is pilot code. It is **not audited** and **not intended for mainnet**.

## License

[MIT](LICENSE)
