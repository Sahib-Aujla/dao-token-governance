// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import { console2 } from "../lib/forge-std/src/console2.sol";
import { DecentralizedResistanceToken } from "./DecentralizedResistanceToken.sol";
// Good luck!

contract Governance {
    error Governance__AlreadyVoted(address);
    error Governance__InsufficientTokenBalance();
    error Governance__InvalidSender();
    error Governance__VotingPeriodEnded();

    event ProposalCreated(uint256 pId, string title, uint256 deadline, address proposer);
    event VoteCasted(uint256 pId, address voter, uint8 vote, uint256 balance);
    event VotesRemoved(address voter, uint8 vote, uint256 balance);

    enum VoteType {
        Againt,
        For,
        Abstain
    }

    mapping(address => VoteType) votersVote;
    mapping(address => bool) hasVoted;

    struct Proposal {
        string title;
        uint256 deadline;
        uint256 votesAgainst;
        uint256 votesFor;
    }

    Proposal[] private proposals;
    DecentralizedResistanceToken immutable i_token;
    uint256 immutable i_votingPeriod;
    uint256 private s_lastTimestamp;
    uint256 activeProposalId;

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
        uint256 pId = proposals.length - 1;
        activeProposalId = pId;
        emit ProposalCreated(pId, p.title, p.deadline, msg.sender);
        return pId;
    }

    function getProposal(uint256 pId) public view returns (string memory title, uint256 deadline, uint256 votes) {
        Proposal memory p = proposals[pId];
        return (p.title, p.deadline, p.votesFor + p.votesAgainst);
    }

    function vote(uint8 voteType) public {
        if (hasVoted[msg.sender] == true) {
            revert Governance__AlreadyVoted(msg.sender);
        }
        uint256 tokenBalance = i_token.balanceOf(msg.sender);
        if (tokenBalance == 0) {
            revert Governance__InsufficientTokenBalance();
        }
        if (proposals[activeProposalId].deadline < block.timestamp) {
            revert Governance__VotingPeriodEnded();
        }
        if (voteType == 0) {
            proposals[activeProposalId].votesAgainst += tokenBalance;
        } else if (voteType == 1) {
            proposals[activeProposalId].votesFor += tokenBalance;
        }
        votersVote[msg.sender] = VoteType(voteType);
        hasVoted[msg.sender] = true;
        emit VoteCasted(activeProposalId, msg.sender, voteType, tokenBalance);
    }

    function removeVotes(address from) public {
        if (msg.sender != address(i_token)) {
            revert Governance__InvalidSender();
        }
    }

    function getResult(uint256 pId) public view returns (bool) {
        Proposal memory p = proposals[pId];
        return p.votesFor > p.votesAgainst;
    }
}
