module MyModule::FeeToken {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;

    struct FeeToken has store, key {
        treasury: address,    
        fee_rate: u64,        
        total_fees_collected: u64, // Total fees collected by treasury
    }


    const E_NOT_INITIALIZED: u64 = 1;
    const E_INSUFFICIENT_BALANCE: u64 = 2;
    const E_INVALID_FEE_RATE: u64 = 3;

    
    public fun initialize_fee_token(admin: &signer, treasury: address, fee_rate: u64) {
        assert!(fee_rate <= 1000, E_INVALID_FEE_RATE); // Max 10% fee
        
        let fee_token = FeeToken {
            treasury,
            fee_rate,
            total_fees_collected: 0,
        };
        move_to(admin, fee_token);
    }

    
    public fun transfer_with_fee(
        sender: &signer, 
        recipient: address, 
        amount: u64, 
        admin: address
    ) acquires FeeToken {
        assert!(exists<FeeToken>(admin), E_NOT_INITIALIZED);
        
        let fee_token = borrow_global_mut<FeeToken>(admin);
        
      
        let fee_amount = (amount * fee_token.fee_rate) / 10000;
        let transfer_amount = amount - fee_amount;
        
       
        let coins = coin::withdraw<AptosCoin>(sender, amount);
        
       
        let fee_coins = coin::extract(&mut coins, fee_amount);
        coin::deposit<AptosCoin>(fee_token.treasury, fee_coins);
        coin::deposit<AptosCoin>(recipient, coins);
        
       
        fee_token.total_fees_collected = fee_token.total_fees_collected + fee_amount;
    }

}
