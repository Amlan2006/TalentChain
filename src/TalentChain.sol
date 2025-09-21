// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;
import {TalentToken} from "./TalentToken.sol";
import {TesterToken} from "./TesterToken.sol";
// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
contract TalentChain {
    address public owner;
    TalentToken public talentToken;
    TesterToken public testerToken;
       constructor(address _talentToken, address _testerToken) {
        owner = msg.sender;
        talentToken = TalentToken(_talentToken); // ✅ Set the token contract
        testerToken = TesterToken(_testerToken); // ✅ Set the token contract
       }
    //Roles
    //1. Admin
    //2. Test Taker(Talent)
    //3. Test Maker
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }
    modifier onlyTestMaker(address _testMaker) {
        require(isTestMaker(_testMaker), "Not test maker");
        _;
    }
    modifier onlyTestTaker(address _testTaker) {
        require(isTestTaker(_testTaker), "Not test taker");
        _;
        
    }
    function isTestMaker(address _testMaker) public view returns (bool) {
        for (uint i = 0; i < testMakers.length; i++) {
            if (testMakers[i] == _testMaker) {
                return true;
            }
        }
        return false;
    }
    function isTestTaker(address _testTaker) public view returns (bool) {
    for (uint i = 0; i < testTakers.length; i++) {
        if (testTakers[i] == _testTaker) {
            return true;
        }
    }
    return false;
    }
    struct Test {
        uint256 testId;
        string testName;
        string testDescription;
        uint256 passingScore;
        address testMaker;
        bool exists;
        string[] questions;
    }
    Test[] public test;
    struct TestResult {
        uint256 testId;
        address testTaker;
        uint256 score;
        bool passed;
        bool exists;
    }
    struct Answers{
        uint256 testId;
        address testTaker; 
        string[] questions;
        string[] answers;

    }
    address[] public testMakers;
    address[] public testTakers;
    uint256 public testCount;
    mapping(address user => string talentName) public talentAddressToName;
    mapping(address user => string testMakerName) public testMakerAddressToName;
    mapping(address user => string testMakerName) public testMakerIDToName;
    mapping(address =>mapping(uint256 => Test)) public testMakerToTestIdToTest;
    mapping(uint256 => address) public testIdToTestMaker;
    // Mapping to store test results
    mapping(uint256 => mapping(address => TestResult)) public testResults;
    // Mapping to store answers
    mapping(uint256 => mapping(address => Answers)) public testAnswers;
    // Mapping to store correct answers for each test
    mapping(uint256 => string[]) public correctAnswers;

    function registerTestMaker(address _testMaker, string memory _testMakerName) external {
        // Logic to register a test maker
        testMakers.push(_testMaker);
        testMakerAddressToName[_testMaker] = _testMakerName;
    }
    function registerTestTaker(address _testTaker, string memory _talentName) external {
        // Logic to register a test taker
        talentAddressToName[_testTaker] = _talentName;
        testTakers.push(_testTaker);
    }

    function createTest(
        string memory _testName,
        string memory _testDescription,
        uint256 _passingScore,
        string[] memory _questions,
        string[] memory _correctAnswers
    ) external onlyTestMaker(msg.sender) {
        testCount++;
        Test storage newTest = testMakerToTestIdToTest[msg.sender][testCount];
        newTest.testName = _testName;
        newTest.testDescription = _testDescription;
        newTest.passingScore = _passingScore;
        newTest.testMaker = msg.sender;
        newTest.exists = true;
        newTest.questions = _questions;
        newTest.testId = testCount;
        test.push(newTest);
        
        // Store the correct answers
        correctAnswers[testCount] = _correctAnswers;
        testIdToTestMaker[testCount] = msg.sender;
    }

    function showTests() external view returns (Test[] memory) {
        return test;
    }
    
    // Function to evaluate test answers
    function evaluateTest(uint256 _testId, string[] memory _submittedAnswers) internal view returns (uint256 score) {
        string[] memory correct = correctAnswers[_testId];
        
        // Check if test has correct answers
        require(correct.length > 0, "Correct answers not set for this test");
        
        // Check if answer counts match
        require(_submittedAnswers.length == correct.length, "Answer count mismatch");
        
        uint256 correctCount = 0;
        
        // Compare each answer
        for (uint i = 0; i < correct.length; i++) {
            if (keccak256(bytes(_submittedAnswers[i])) == keccak256(bytes(correct[i]))) {
                correctCount++;
            }
        }
        
        // Calculate percentage score
        score = (correctCount * 100) / correct.length;
    }
    
    // Function for test takers to give/take a test
    function giveTest(
        uint256 _testId,
        string[] memory _answers,
        bool loveTheTest
    ) external onlyTestTaker(msg.sender) {
        // Check if test exists
        require(_testId > 0 && _testId <= testCount, "Test does not exist");
        
        // Get the test
        Test storage currentTest = test[_testId - 1];
        require(currentTest.exists, "Test does not exist");
        
        // Check if answers length matches questions length
        require(_answers.length == currentTest.questions.length, "Answers count mismatch");
        
        // Store the answers
        Answers storage answer = testAnswers[_testId][msg.sender];
        answer.testId = _testId;
        answer.testTaker = msg.sender;
        answer.questions = currentTest.questions;
        answer.answers = _answers;
        
        // Evaluate the test
        uint256 score = evaluateTest(_testId, _answers);
        bool passed = score >= currentTest.passingScore;
        if(passed){
            talentToken.mint(msg.sender, 100);
        }
        if(!passed && talentToken.balanceOf(msg.sender) >= 10){
            talentToken.burn(msg.sender, 10);
        }
        if(loveTheTest){
            testerToken.mint(currentTest.testMaker, 5);

        }
        // Store the result
        TestResult storage result = testResults[_testId][msg.sender];
        result.testId = _testId;
        result.testTaker = msg.sender;
        result.score = score;
        result.passed = passed;
        result.exists = true;
        
        // Emit an event
        emit TestTaken(_testId, msg.sender, score, passed);
    }
    
    // Event to log when a test is taken
    event TestTaken(uint256 indexed testId, address indexed testTaker, uint256 score, bool passed);
    
    // Function to get test result
    function getTestResult(uint256 _testId) external view returns (TestResult memory) {
        return testResults[_testId][msg.sender];
    }
    
    // Function to get submitted answers
    function getTestAnswers(uint256 _testId) external view returns (Answers memory) {
        return testAnswers[_testId][msg.sender];
    }

        // Function to show all test takers with their token holdings
    function getTestTakersWithBalance() external view returns (address[] memory takers, uint256[] memory balances) {
        uint256 length = testTakers.length;
        takers = new address[](length);
        balances = new uint256[](length);

        for (uint256 i = 0; i < length; i++) {
            address t = testTakers[i];
            takers[i] = t;
            balances[i] = talentToken.balanceOf(t);
        }
        return (takers, balances);
    }
    function getTestMakersWithBalance() external view returns (address[] memory makers, uint256[] memory balances) {
        uint256 length = testMakers.length;
        makers = new address[](length);
        balances = new uint256[](length);

        for (uint256 i = 0; i < length; i++) {
            address m = testMakers[i];
            makers[i] = m;
            balances[i] = testerToken.balanceOf(m);
        }
        return (makers, balances);
    }
}