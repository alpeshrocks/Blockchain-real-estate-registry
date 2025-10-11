const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("End-to-end property sale + rental flow", function () {
  it("sale with tax + rental create/pay/end", async function () {
    const [admin, buyer, seller, tenant] = await ethers.getSigners();

    const PropertyRegistry = await ethers.getContractFactory("PropertyRegistry");
    const Fractionalizer = await ethers.getContractFactory("Fractionalizer");
    const Approvals = await ethers.getContractFactory("Approvals");
    const TaxModule = await ethers.getContractFactory("TaxModule");
    const DIDRegistry = await ethers.getContractFactory("DIDRegistry");
    const GovAuthority = await ethers.getContractFactory("GovAuthority");
    const TaxOracleMock = await ethers.getContractFactory("TaxOracleMock");
    const Escrow = await ethers.getContractFactory("Escrow");
    const RentalAgreement = await ethers.getContractFactory("RentalAgreement");

    const property = await PropertyRegistry.deploy(admin.address);
    const fractionalizer = await Fractionalizer.deploy(admin.address);
    const approvals = await Approvals.deploy();
    const taxModule = await TaxModule.deploy(admin.address);
    const did = await DIDRegistry.deploy(admin.address);
    const gov = await GovAuthority.deploy(admin.address);
    const oracle = await TaxOracleMock.deploy();
    await taxModule.setOracle(await oracle.getAddress());
    const escrow = await Escrow.deploy(await property.getAddress(), await approvals.getAddress(), await taxModule.getAddress(), await did.getAddress());
    const rental = await RentalAgreement.deploy(await property.getAddress());

    await taxModule.setBaseRate(admin.address, 200); // 2%
    await oracle.set(admin.address, 100); // +1%

    // Register property to seller
    await property.connect(admin).registerProperty(seller.address, "ipfs://meta/1", "34.0522N", "118.2437W", "QmDocHash");
    const tokenId = 1;

    // KYC
    await did.setVerified(buyer.address, true);
    await did.setVerified(seller.address, true);

    // Create sale deal
    const price = ethers.parseEther("5");
    const id = await escrow.connect(admin).createDeal.staticCall(tokenId, buyer.address, seller.address, admin.address, price);
    await escrow.connect(admin).createDeal(tokenId, buyer.address, seller.address, admin.address, price);

    await approvals.approve(id, "buyer");
    await approvals.approve(id, "seller");
    await approvals.approve(id, "lender");
    await approvals.approve(id, "government");

    await escrow.connect(buyer).fund(id, { value: price });
    await escrow.connect(admin).settle(id);
    expect(await property.ownerOf(tokenId)).to.equal(buyer.address);

    // Buyer becomes landlord; create rental to tenant
    const now = (await ethers.provider.getBlock('latest')).timestamp;
    const leaseId = await rental.connect(buyer).createLease.staticCall(tokenId, tenant.address, ethers.parseEther("0.1"), now, now + 30*24*3600);
    await rental.connect(buyer).createLease(tokenId, tenant.address, ethers.parseEther("0.1"), now, now + 30*24*3600);

    // Tenant pays rent
    await rental.connect(tenant).payRent(leaseId, { value: ethers.parseEther("0.1") });

    // End lease
    await rental.connect(tenant).endLease(leaseId);
  });
});
