// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ISignatureVerifier} from "./verifiers/ISignatureVerifier.sol";

/// @title AgileVerifierDemo
/// @notice Proof of concept for crypto agility: the contract never checks
///         signatures itself, it asks a swappable verifier. Point it at a
///         post-quantum verifier later and nothing else changes.
/// @dev Demo only. Not wired into the token in this pilot.
contract AgileVerifierDemo is Ownable {
    ISignatureVerifier public verifier;
    bytes public signerKey;

    event VerifierUpdated(address indexed verifier, string scheme);

    constructor(ISignatureVerifier verifier_, bytes memory signerKey_, address owner_) Ownable(owner_) {
        verifier = verifier_;
        signerKey = signerKey_;
    }

    function setVerifier(ISignatureVerifier newVerifier, bytes calldata newSignerKey) external onlyOwner {
        verifier = newVerifier;
        signerKey = newSignerKey;
        emit VerifierUpdated(address(newVerifier), newVerifier.scheme());
    }

    /// @notice True if `signature` over `digest` comes from the current signer.
    function isAuthorised(bytes32 digest, bytes calldata signature) external view returns (bool) {
        return verifier.verify(signerKey, digest, signature);
    }
}
