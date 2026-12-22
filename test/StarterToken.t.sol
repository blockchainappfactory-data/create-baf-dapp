// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {StarterToken} from "../contracts/StarterToken.sol";
import {AgileVerifierDemo} from "../contracts/AgileVerifierDemo.sol";
import {ECDSAVerifier} from "../contracts/verifiers/ECDSAVerifier.sol";
import {ISignatureVerifier} from "../contracts/verifiers/ISignatureVerifier.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC20Capped} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Capped.sol";

/// @dev Stand-in for a future post-quantum verifier. NOT secure: test use only.
contract MockPQVerifier is ISignatureVerifier {
    function scheme() external pure returns (string memory) {
        return "MOCK-PQ";
    }

    function verify(bytes calldata signerKey, bytes32 digest, bytes calldata signature)
        external
        pure
        returns (bool)
    {
        return keccak256(signature) == keccak256(abi.encodePacked(keccak256(abi.encodePacked(signerKey, digest))));
    }
}

contract StarterTokenTest is Test {
    StarterToken token;
    address owner = makeAddr("owner");
    address alice = makeAddr("alice");

    uint256 constant CAP = 1_000_000 ether;
    uint256 constant INITIAL = 100_000 ether;

    function setUp() public {
        token = new StarterToken("Starter Token", "START", CAP, INITIAL, owner);
    }

    function test_InitialState() public view {
        assertEq(token.name(), "Starter Token");
        assertEq(token.symbol(), "START");
        assertEq(token.cap(), CAP);
        assertEq(token.balanceOf(owner), INITIAL);
        assertEq(token.owner(), owner);
    }

    function test_OwnerCanMint() public {
        vm.prank(owner);
        token.mint(alice, 10 ether);
        assertEq(token.balanceOf(alice), 10 ether);
    }

    function test_RevertWhen_NonOwnerMints() public {
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, alice));
        vm.prank(alice);
        token.mint(alice, 1 ether);
    }

    function test_RevertWhen_MintExceedsCap() public {
        vm.expectRevert(abi.encodeWithSelector(ERC20Capped.ERC20ExceededCap.selector, CAP + 1, CAP));
        vm.prank(owner);
        token.mint(alice, CAP - INITIAL + 1);
    }
}

contract AgileVerifierDemoTest is Test {
    function test_SwapFromECDSAToPostQuantum() public {
        uint256 pk = 0xA11CE;
        bytes32 digest = keccak256("approve something");

        AgileVerifierDemo demo =
            new AgileVerifierDemo(new ECDSAVerifier(), abi.encode(vm.addr(pk)), address(this));

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(pk, digest);
        bytes memory ecdsaSig = abi.encodePacked(r, s, v);
        assertTrue(demo.isAuthorised(digest, ecdsaSig));

        // Swap the scheme. Same contract, same address, no migration.
        bytes memory pqKey = hex"c0ffee";
        demo.setVerifier(new MockPQVerifier(), pqKey);

        assertFalse(demo.isAuthorised(digest, ecdsaSig));
        bytes memory pqSig = abi.encodePacked(keccak256(abi.encodePacked(pqKey, digest)));
        assertTrue(demo.isAuthorised(digest, pqSig));
    }
}
