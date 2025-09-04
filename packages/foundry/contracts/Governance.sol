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
    error Governance__VotingInProgress();

    event ProposalCreated(uint256 pId, string title, uint256 deadline, address proposer);
    event VoteCasted(uint256 pId, address voter, uint8 vote, uint256 balance);
    event VotesRemoved(address voter, uint8 vote, uint256 balance);

    enum VoteType {
        Against,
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
    uint256 queuedProposalId;

    constructor(address _token, uint256 _votingPeriod) {
        i_token = DecentralizedResistanceToken(_token);
        i_votingPeriod = _votingPeriod;
        s_lastTimestamp = block.timestamp;
        activeProposalId = type(uint256).max;
        queuedProposalId = type(uint256).max;
    }

    function _refreshProposals() internal {
        // If active expired → promote queued
        if (activeProposalId != type(uint256).max && block.timestamp > proposals[activeProposalId].deadline) {
            activeProposalId = queuedProposalId;
            queuedProposalId = type(uint256).max;
        }
    }

    function propose(string memory title) public returns (uint256) {
        if (i_token.balanceOf(msg.sender) == 0) {
            revert Governance__InsufficientTokenBalance();
        }
        // Auto-promote queued proposal if active expired
        _refreshProposals();

        if (activeProposalId == type(uint256).max) {
            // No active → becomes active
            Proposal storage p = proposals.push();
            p.deadline = block.timestamp + i_votingPeriod;
            p.title = title;
            uint256 pId = proposals.length - 1;
            activeProposalId = pId;

            emit ProposalCreated(pId, p.title, p.deadline, msg.sender);
            return pId;
        } else if (queuedProposalId == type(uint256).max) {
            // Active exists, but queue empty → goes to queue
            Proposal storage p = proposals.push();
            p.deadline = block.timestamp + i_votingPeriod;
            p.title = title;
            uint256 pId = proposals.length - 1;
            queuedProposalId = pId;

            emit ProposalCreated(pId, p.title, p.deadline, msg.sender);
            return pId;
        } else {
            // Both slots full
            revert Governance__VotingInProgress();
        }
    }

    function getProposal(uint256 pId) public view returns (string memory title, uint256 deadline, uint256 votes) {
        Proposal memory p = proposals[pId];
        return (p.title, p.deadline, p.votesFor + p.votesAgainst);
    }

    function vote(uint8 voteType) public {
        _refreshProposals();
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
        hasVoted[msg.sender] = voteType == 2 ? false : true;
        emit VoteCasted(activeProposalId, msg.sender, voteType, tokenBalance);
    }

    function removeVotes(address from) public {
        if (msg.sender != address(i_token)) {
            revert Governance__InvalidSender();
        }
        _refreshProposals();
        Proposal storage p = proposals[activeProposalId];
        uint256 tokenBalance = i_token.balanceOf(from);
        if (votersVote[from] == VoteType.For) {
            p.votesFor -= tokenBalance;
        } else if (votersVote[from] == VoteType.Against) {
            p.votesAgainst -= tokenBalance;
        }
        hasVoted[from] = false;
        emit VotesRemoved(from, uint8(votersVote[from]), tokenBalance);
    }

    function getResult(uint256 pId) public view returns (bool) {
        Proposal memory p = proposals[pId];
        if (block.timestamp <= p.deadline) {
            revert Governance__VotingInProgress();
        }
        return p.votesFor > p.votesAgainst;
    }
}
