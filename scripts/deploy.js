const hre = require("hardhat");

async function main() {
    const ExamManagement = await hre.ethers.getContractFactory("ExamManagement");
    const contract = await ExamManagement.deploy();
    await contract.deployed();

    console.log("ExamManagement deployed to:", contract.address);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
