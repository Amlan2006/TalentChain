// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "forge-std/Script.sol";
import "forge-std/console.sol";

import "../src/TalentToken.sol";
import "../src/TesterToken.sol";
import "../src/TalentChain.sol";

contract DeployAll is Script {
    function run() external {
        vm.startBroadcast();

        // Deploy the ERC20 tokens
        TalentToken talentToken = new TalentToken();
        console.log("Deployed TalentToken at:", address(talentToken));

        TesterToken testerToken = new TesterToken();
        console.log("Deployed TesterToken at:", address(testerToken));

        // Deploy TalentChain with token addresses
        TalentChain talentChain = new TalentChain(
            address(talentToken),
            address(testerToken)
        );
        console.log("Deployed TalentChain at:", address(talentChain));

        vm.stopBroadcast();
    }
}
