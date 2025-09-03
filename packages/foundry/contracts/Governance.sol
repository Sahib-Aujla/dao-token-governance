// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {console2} from "../lib/forge-std/src/console2.sol";
import {DecentralizedResistanceToken} from "./DecentralizedResistanceToken.sol";
// Good luck!

contract Governance {
    event ProposalCreated(
        uint pId,
        string title,
        uint deadline,
        address proposer
    );
    event VoteCasted(uint pId, address voter, uint8 vote, uint balance);
    event VotesRemoved(address voter, uint8 vote, uint balance);

    DecentralizedResistanceToken immutable i_token;
    uint256 immutable i_votingPeriod;
    uint256 private s_lastTimestamp;

    constructor(address _token, uint _votingPeriod) {
        i_token = DecentralizedResistanceToken(_token);
        i_votingPeriod = _votingPeriod;
        s_lastTimestamp = block.timestamp;
    }
    function propose(string memory title) public returns (uint) {}
    function getProposal(
        uint pId
    ) public view returns (string memory title, uint deadline, uint votes) {}
    function vote(uint8 voteType) public {}
    function removeVotes(address from) public {}
    function getResult(uint pId) public view returns (bool) {}
}
