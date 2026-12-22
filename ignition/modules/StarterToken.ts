import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";
import { parseEther } from "viem";

/** Deploys the pilot token to the local Hardhat network. */
export default buildModule("StarterTokenModule", (m) => {
  const owner = m.getAccount(0);

  const token = m.contract("StarterToken", [
    m.getParameter("name", "Starter Token"),
    m.getParameter("symbol", "START"),
    m.getParameter("cap", parseEther("1000000")),
    m.getParameter("initialSupply", parseEther("100000")),
    owner,
  ]);

  return { token };
});
