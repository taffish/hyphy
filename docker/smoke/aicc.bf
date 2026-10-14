LoadFunctionLibrary ("libv3/convenience/math.bf");
assert (math.GetIC (-10, 10, 10) == math.Infinity, "AICc must reject underdetermined fits");
assert (math.GetIC (-10, 9, 10) == math.Infinity, "AICc must guard its zero denominator");
assert (math.GetIC (-10, 2, 10) > 20, "valid AICc must remain finite and penalized");
assert (math.GetIC (-10, 2, 10) < 30, "valid AICc changed unexpectedly");
fprintf (stdout, "TAFFISH_HYPHY_AICC_OK\n");
