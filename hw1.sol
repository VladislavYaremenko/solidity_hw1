// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
//1
contract Counter 
{
    int256 private counter;
    function increment() public 
    {
        counter++;
    }
    function decrement() public 
    {
        counter--;
    }
    function getCounter() public view returns (int256) 
    {
        return counter;
    }
}

//2
contract TodoList 
{
    string[] private tasks;
    function addTask(string memory _task) public 
    {
        tasks.push(_task);
    }
    function deleteTask(uint index) public 
    {
        require(index < tasks.length, "Invalid index");

        tasks[index] = tasks[tasks.length - 1];
        tasks.pop();
    }
    function getTasks() public view returns (string[] memory) 
    {
        return tasks;
    }
}

//3
contract ProductStore 
{
    struct Product 
    {
        string name;
        uint price;
    }
    Product[] public products;
    address payable public owner;
    constructor() 
    {
        owner = payable(msg.sender);
    }
    function addProduct
    (
        string memory _name,
        uint _price
    ) public 
    {
        products.push(Product(_name, _price));
    }
    function buyProduct(uint index) public payable 
    {
        require(index < products.length, "Invalid product");
        require(msg.value >= products[index].price,"Not enough funds");
        owner.transfer(msg.value);
    }
    function getProducts()
        public
        view
        returns (Product[] memory)
    {
        return products;
    }
}

//4
contract Voting {
    struct Candidate 
    {
        string name;
        uint votes;
    }
    Candidate[] public candidates;
    constructor() 
    {
        candidates.push(Candidate("Vlad", 0));
        candidates.push(Candidate("Misha", 0));
        candidates.push(Candidate("Danil", 0));
    }
    function vote(uint candidateIndex) public {
        require(
            candidateIndex < candidates.length,
            "Invalid candidate"
        );
        candidates[candidateIndex].votes++;
    }
    function getResults()
        public
        view
        returns (Candidate[] memory)
    {
        return candidates;
    }
}

//5
contract SubscriptionService 
{
    address public admin;
    uint public subscriptionPrice;
    uint public subscriptionPeriod = 30 days;
    mapping(address => uint) public subscriptionEnd;
    constructor(uint _price) 
    {
        admin = msg.sender;
        subscriptionPrice = _price;
    }
    modifier onlyAdmin() 
    {
        require(msg.sender == admin, "Not admin");
        _;
    }
    function subscribe() public payable 
    {
        require(
            msg.value >= subscriptionPrice,
            "Insufficient payment"
        );
        subscriptionEnd[msg.sender] =
            block.timestamp +
            subscriptionPeriod;
    }
    function hasActiveSubscription(
        address user
    ) public view returns (bool) 
    {
        return subscriptionEnd[user] > block.timestamp;
    }
    function changePrice(
        uint newPrice
    ) public onlyAdmin 
    {
        subscriptionPrice = newPrice;
    }
}

//6
contract CommunityFunding 
{
    struct Project 
    {
        string description;
        uint requestedAmount;
        uint votes;
        address payable creator;
    }
    Project[] public projects;
    mapping(address => mapping(uint => bool))
        public hasVoted;
    function proposeProject(
        string memory _description,
        uint _amount
    ) public 
    {
        projects.push(
            Project(
                _description,
                _amount,
                0,
                payable(msg.sender)
            )
        );
    }
    function vote(uint projectId) public 
    {
        require(
            projectId < projects.length,
            "Invalid project"
        );

        require(
            !hasVoted[msg.sender][projectId],
            "Already voted"
        );

        hasVoted[msg.sender][projectId] = true;
        projects[projectId].votes++;
    }

    function fundProject(
        uint projectId
    ) public payable 
    {
        require(
            projectId < projects.length,
            "Invalid project"
        );
        Project storage project =
            projects[projectId];

        uint maxVotes = 0;
        uint winnerId = 0;

        for (uint i = 0; i < projects.length; i++) 
        {
            if (projects[i].votes > maxVotes) 
            {
                maxVotes = projects[i].votes;
                winnerId = i;
            }
        }
        require(
            projectId == winnerId,
            "Project is not winner"
        );
        require(
            msg.value >= project.requestedAmount,
            "Not enough funds"
        );
        project.creator.transfer(
            project.requestedAmount
        );
    }

    function getProjects()
        public
        view
        returns (Project[] memory)
    {
        return projects;
    }
}