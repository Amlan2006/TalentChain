// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

contract TalentChain {
    address public owner;
    
    constructor() {
        owner = msg.sender;
    }
    //Roles
    //1. Admin
    //2. Test Taker(Talent)
    //3. Test Maker
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }
    modifier onlyTestMaker(addres _testMaker) {
        require(msg.sender == _testMaker, "Not test maker");
        _;
    }
    modifier onlyTestTaker(address _testTaker) {
        require(msg.sender == _testTaker, "Not test taker");
        _;
        
    }
    struct Test {
        string testName;
        string testDescription;
        uint256 passingScore;
        address testMaker;
        bool exists;
        string[] questions;
    }
    struct TestResult {
        address testTaker;
        uint256 score;
        bool passed;
        bool exists;
    }
    struct Answers{
        address testTaker; 
        string[] questions;
        string[] answers;

    }
    address[] public testMakers;
    address[] public testTakers;
    uint256 public testCount;
    mapping(address user => string talentName) public talentIDToName;
    mapping(address user => string testMakerName) public testMakerIDToName;
    mapping(address =>mapping(uint256 => Test)) public testIdToTestMakerToTest;


    function registerTestMaker(address _testMaker) external onlyOwner {
        // Logic to register a test maker
        testMakers.push(_testMaker);
        

    }
    function registerTestTaker(address _testTaker, string memory _talentName) external onlyOwner {
        // Logic to register a test taker
        talentIDToName[_testTaker] = _talentName;
        testTakers.push(_testTaker);
    }
    
}