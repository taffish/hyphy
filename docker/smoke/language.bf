GetString (version, HYPHY_VERSION, 0);
assert (+version >= 2.5, "HyPhy 2.5 or newer is required");

LoadFunctionLibrary ("libv3/UtilityFunctions.bf");
values = {{1, 2, 3}};
squares = utility.Map (values, "_value_", "_value_^2");
assert (squares[2] == 9, "standard HBL library calculation failed");

fprintf (stdout, "TAFFISH_HYPHY_HBL_OK\n");
