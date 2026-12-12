import { describe, expect, it } from "vitest";

import { isStoreAdminEmail } from "@/lib/store";

describe("store administrator access", () => {
  it("only recognizes the supplied administrator email", () => {
    expect(isStoreAdminEmail("adarsh662007@gmail.com")).toBe(true);
    expect(isStoreAdminEmail("other@example.com")).toBe(false);
    expect(isStoreAdminEmail("adarsh662007@gmail.com.attacker@example.com")).toBe(false);
  });
});