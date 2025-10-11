const hre = require("hardhat");
const fs = require("fs");
const path = require("path");

async function main() {
  const [deployer] = await hre.ethers.getSigners();

  const PropertyRegistry = await hre.ethers.getContractFactory("PropertyRegistry");
  const Fractionalizer = await hre.ethers.getContractFactory("Fractionalizer");
  const Approvals = await hre.ethers.getContractFactory("Approvals");
  const TaxModule = await hre.ethers.getContractFactory("TaxModule");
  const DIDRegistry = await hre.ethers.getContractFactory("DIDRegistry");
  const GovAuthority = await hre.ethers.getContractFactory("GovAuthority");
  const TaxOracleMock = await hre.ethers.getContractFactory("TaxOracleMock");
  const Escrow = await hre.ethers.getContractFactory("Escrow");
  const RentalAgreement = await hre.ethers.getContractFactory("RentalAgreement");

  const property = await PropertyRegistry.deploy(deployer.address);
  await property.waitForDeployment();

  const fractionalizer = await Fractionalizer.deploy(deployer.address);
  await fractionalizer.waitForDeployment();

  const approvals = await Approvals.deploy();
  await approvals.waitForDeployment();

  const taxModule = await TaxModule.deploy(deployer.address);
  await taxModule.waitForDeployment();

  const did = await DIDRegistry.deploy(deployer.address);
  await did.waitForDeployment();

  const gov = await GovAuthority.deploy(deployer.address);
  await gov.waitForDeployment();

  const oracle = await TaxOracleMock.deploy();
  await oracle.waitForDeployment();
  await (await taxModule.setOracle(await oracle.getAddress())).wait();

  const escrow = await Escrow.deploy(
    await property.getAddress(),
    await approvals.getAddress(),
    await taxModule.getAddress(),
    await did.getAddress()
  );
  await escrow.waitForDeployment();

  const rental = await RentalAgreement.deploy(await property.getAddress());
  await rental.waitForDeployment();

  await (await taxModule.setBaseRate(deployer.address, 250)).wait(); // 2.5%
  await (await oracle.set(deployer.address, 50)).wait(); // +0.5%

  const addresses = {
    PropertyRegistry: await property.getAddress(),
    Fractionalizer: await fractionalizer.getAddress(),
    Approvals: await approvals.getAddress(),
    TaxModule: await taxModule.getAddress(),
    DIDRegistry: await did.getAddress(),
    GovAuthority: await gov.getAddress(),
    TaxOracle: await oracle.getAddress(),
    Escrow: await escrow.getAddress(),
    RentalAgreement: await rental.getAddress(),
    DefaultRegion: deployer.address
  };

  const outServer = path.join(__dirname, "..", "server", "addresses.json");
  const outWeb = path.join(__dirname, "..", "web", "addresses.json");
  fs.writeFileSync(outServer, JSON.stringify(addresses, null, 2));
  fs.writeFileSync(outWeb, JSON.stringify(addresses, null, 2));

  console.log("Deployed addresses:", addresses);
}

main().catch((e) => { console.error(e); process.exit(1); });
