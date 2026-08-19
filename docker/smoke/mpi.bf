assert (MPI_NODE_COUNT == 2, "the smoke test requires exactly two MPI ranks");

MPISend (1, "return 6*7;");
MPIReceive (1, from_node, result);
assert (+result == 42, "MPI worker returned an unexpected result");

fprintf (stdout, "TAFFISH_HYPHY_MPI_OK\n");
