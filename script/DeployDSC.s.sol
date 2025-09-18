// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {DecentralizedStableCoin} from "../src/DecentralizedStableCoin.sol";
import {DSCEngine} from "../src/DSCEngine.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployDSC is Script {
    address[] public tokenAddresses;
    address[] public priceFeedAddresses;

    function run() external returns (DecentralizedStableCoin, DSCEngine, HelperConfig) {
        HelperConfig config = new HelperConfig();

        (address wethUsdPriceFeed, address wbtcUsdPriceFeed, address weth, address wbtc, uint256 deployerKey) = config.activeNetworkConfig();

        tokenAddresses = [weth, wbtc];
        priceFeedAddresses = [wethUsdPriceFeed, wbtcUsdPriceFeed];

        // vm.startBroadcast(deployerKey);
        // DecentralizedStableCoin dsc = new DecentralizedStableCoin();
        // DSCEngine engine = new DSCEngine(tokenAddresses, priceFeedAddresses, address(dsc));

        // if (transferOwnership) {
        // dsc.transferOwnership(address(engine));
        // }

         vm.startBroadcast(deployerKey);
    
        // Step 1: Deploy DSC with deployer as temporary owner
        DecentralizedStableCoin dsc = new DecentralizedStableCoin(vm.addr(deployerKey));
        
        // Step 2: Deploy DSCEngine  
        DSCEngine engine = new DSCEngine(tokenAddresses, priceFeedAddresses, address(dsc));
        
        // Step 3: Transfer ownership to DSCEngine
        dsc.transferOwnership(address(engine));
        
        vm.stopBroadcast();
        return (dsc, engine, config);
    }
}