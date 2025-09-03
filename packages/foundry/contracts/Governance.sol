// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import { console2 } from "../lib/forge-std/src/console2.sol";
import { DecentralizedResistanceToken } from "./DecentralizedResistanceToken.sol";
// Good luck!

contract Governance {
    event ProposalCreated(uint256 pId, string title, uint256 deadline, address proposer);
    event VoteCasted(uint256 pId, address voter, uint8 vote, uint256 balance);
    event VotesRemoved(address voter, uint8 vote, uint256 balance);

    struct Proposal {
        string title;
        uint256 deadline;
        uint256 votes;
    }

    Proposal[] private proposals;
    DecentralizedResistanceToken immutable i_token;
    uint256 immutable i_votingPeriod;
    uint256 private s_lastTimestamp;

    constructor(address _token, uint256 _votingPeriod) {
        i_token = DecentralizedResistanceToken(_token);
        i_votingPeriod = _votingPeriod;
        s_lastTimestamp = block.timestamp;
    }

    function propose(string memory title) public returns (uint256) {
        //create a new proposal
        Proposal storage p = proposals.push();
        p.deadline = block.timestamp + i_votingPeriod;
        p.title = title;
        p.votes = 0;
        uint256 pId = proposals.length - 1;
        emit ProposalCreated(pId, p.title, p.deadline, msg.sender);
        return pId;
    }

    function getProposal(uint256 pId) public view returns (string memory title, uint256 deadline, uint256 votes) {
        Proposal memory p = proposals[pId];
        return (p.title, p.deadline, p.votes);
    }

    function vote(uint8 voteType) public { }
    function removeVotes(address from) public { }
    function getResult(uint256 pId) public view returns (bool) { }
}
