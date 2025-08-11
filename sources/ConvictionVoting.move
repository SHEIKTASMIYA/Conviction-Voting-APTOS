module tasmiya_addr::ConvictionVoting {
    use aptos_framework::signer;
    use aptos_framework::timestamp;
    struct Proposal has store, key {
        yes_votes: u64,
        no_votes: u64,
        total_voters: u64,
        created_at: u64,
    }
    struct VoterRecord has store, key, drop {
        vote_choice: bool,
        vote_time: u64,
        conviction_weight: u64,
    }
    public fun create_proposal(creator: &signer) {
        let current_time = timestamp::now_seconds();
        let proposal = Proposal {
            yes_votes: 0,
            no_votes: 0,
            total_voters: 0,
            created_at: current_time,
        };
        move_to(creator, proposal);
    }
    public fun cast_vote(
        voter: &signer, 
        proposal_owner: address, 
        vote_choice: bool
    ) acquires Proposal, VoterRecord {
        let voter_addr = signer::address_of(voter);
        let current_time = timestamp::now_seconds();
        let conviction_weight = calculate_conviction_weight(current_time);
        if (exists<VoterRecord>(voter_addr)) {
            let old_record = move_from<VoterRecord>(voter_addr);
            let proposal = borrow_global_mut<Proposal>(proposal_owner);
            if (old_record.vote_choice) {
                proposal.yes_votes = proposal.yes_votes - old_record.conviction_weight;
            } else {
                proposal.no_votes = proposal.no_votes - old_record.conviction_weight;
            };
        } else {
            let proposal = borrow_global_mut<Proposal>(proposal_owner);
            proposal.total_voters = proposal.total_voters + 1;
        };
        let proposal = borrow_global_mut<Proposal>(proposal_owner);
        if (vote_choice) {
            proposal.yes_votes = proposal.yes_votes + conviction_weight;
        } else {
            proposal.no_votes = proposal.no_votes + conviction_weight;
        };
        let voter_record = VoterRecord {
            vote_choice,
            vote_time: current_time,
            conviction_weight,
        };
        move_to(voter, voter_record);
    }
    fun calculate_conviction_weight(current_time: u64): u64 {
        let base_weight = 1;
        let time_bonus = (current_time % 1000) / 100;
        base_weight + time_bonus
    }
}