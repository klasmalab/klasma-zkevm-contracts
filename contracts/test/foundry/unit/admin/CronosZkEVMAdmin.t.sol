// SPDX-License-Identifier: MIT

pragma solidity 0.8.24;

import {AdminTest} from "../zksync_contracts_v23/state-transition/chain-deps/facets/Admin/_Admin_Shared.t.sol";
import {KlasmaZkEVMAdmin} from "../../../../admin/KlasmaZkEVMAdmin.sol";
import {AdminFacet} from  "../../../../zksync_contracts_v24/state-transition/chain-deps/facets/Admin.sol";
import {FeeParams, PubdataPricingMode} from "../../../../zksync_contracts_v24/state-transition/chain-deps/ZkSyncHyperchainStorage.sol";


contract KlasmaZkEVMAdminTest is AdminTest {
    KlasmaZkEVMAdmin internal klasmaZkEVMAdmin;
    address internal admin;

    function setUp() public override {
        AdminTest.setUp();
        admin = makeAddr("admin");
        klasmaZkEVMAdmin = new KlasmaZkEVMAdmin(address(adminFacet), admin);
        //Make KlasmaZkEVMAdmin the admin of the admin facet
        address facetAdmin = utilsFacet.util_getAdmin();
        address pendingAdmin = address(klasmaZkEVMAdmin);
        vm.startPrank(facetAdmin);
        adminFacet.setPendingAdmin(pendingAdmin);
        assertEq(utilsFacet.util_getPendingAdmin(), pendingAdmin);

        vm.startPrank(pendingAdmin);
        adminFacet.acceptAdmin();
        assertEq(utilsFacet.util_getPendingAdmin(), address(0));
        assertEq(utilsFacet.util_getAdmin(), pendingAdmin);
    }


    function test_transferAdmin_nonadmin_shouldrevert() public {
        address user = makeAddr("sender");
        vm.deal(user, 1 ether);
        vm.startPrank(user);
        vm.expectRevert();
        klasmaZkEVMAdmin.transferAdmin(user);
    }

    function test_transferAdmin_admin_success() public {
        vm.deal(admin, 1 ether);
        vm.startPrank(admin);
        address user = makeAddr("sender");
        klasmaZkEVMAdmin.transferAdmin(address(user));

        // test new admin
        vm.deal(user, 1 ether);
        vm.startPrank(user);
        address user2 = makeAddr("sender2");
        klasmaZkEVMAdmin.setOracle(user);

        // test old admin got revoked
        vm.startPrank(admin);
        vm.expectRevert();
        klasmaZkEVMAdmin.setOracle(user2);
    }

    function test_setOracle_nonadmin_shouldrevert() public {
        address user = makeAddr("sender");
        vm.deal(user, 1 ether);
        vm.startPrank(user);
        vm.expectRevert();
        klasmaZkEVMAdmin.setOracle(user);
    }

    function test_setOracle_admin_success() public {
        vm.deal(admin, 1 ether);
        vm.startPrank(admin);
        address user = makeAddr("sender");
        klasmaZkEVMAdmin.setOracle(user);
    }

    function test_revokeOracle_nonadmin_shouldrevert() public {
        address user = makeAddr("sender");
        vm.deal(user, 1 ether);
        vm.startPrank(user);
        vm.expectRevert();
        klasmaZkEVMAdmin.revokeOracle(user);
    }

    function test_revokeOracle_admin_success() public {
        vm.deal(admin, 1 ether);
        vm.startPrank(admin);
        address user = makeAddr("sender");
        klasmaZkEVMAdmin.revokeOracle(user);
    }

    function test_setPendingAdmin_nonadmin_shouldrevert() public {
        address user = makeAddr("sender");
        vm.deal(user, 1 ether);
        vm.startPrank(user);
        vm.expectRevert();
        klasmaZkEVMAdmin.transferAdmin(user);
    }

    function test_setPendingAdmin_admin_success() public {
        vm.deal(admin, 1 ether);
        vm.startPrank(admin);
        address user = makeAddr("sender");
        klasmaZkEVMAdmin.setPendingAdmin(user);
    }

    function test_acceptAdmin_nonadmin_shouldrevert() public {
        // Set klasmaZkEVMAdmin pending admin first
        vm.deal(admin, 1 ether);
        vm.startPrank(admin);
        klasmaZkEVMAdmin.setPendingAdmin(address(klasmaZkEVMAdmin));

        // Accept admin
        address user = makeAddr("sender");
        vm.deal(user, 1 ether);
        vm.startPrank(user);
        vm.expectRevert();
        klasmaZkEVMAdmin.acceptAdmin();
    }

    function test_acceptAdmin_admin_success() public {
        // Set klasmaZkEVMAdmin pending admin first
        vm.deal(admin, 1 ether);
        vm.startPrank(admin);
        klasmaZkEVMAdmin.setPendingAdmin(address(klasmaZkEVMAdmin));

        // Accept admin
        klasmaZkEVMAdmin.acceptAdmin();
    }

    function test_changeFeeParamsPendingAdmin_nonadmin_shouldrevert() public {
        address user = makeAddr("sender");
        vm.deal(user, 1 ether);
        vm.startPrank(user);
        vm.expectRevert();
        FeeParams memory newFeeParams = FeeParams({
            pubdataPricingMode: PubdataPricingMode.Rollup,
            batchOverheadL1Gas: 2_000_000,
            maxPubdataPerBatch: 220_000,
            maxL2GasPerBatch: 100_000_000,
            priorityTxMaxPubdata: 100_000,
            minimalL2GasPrice: 450_000_000
        });
        klasmaZkEVMAdmin.changeFeeParams(newFeeParams);
    }

    function test_changeFeeParams_admin_success() public {
        vm.deal(admin, 1 ether);
        vm.startPrank(admin);
        FeeParams memory newFeeParams = FeeParams({
            pubdataPricingMode: PubdataPricingMode.Rollup,
            batchOverheadL1Gas: 2_000_000,
            maxPubdataPerBatch: 220_000,
            maxL2GasPerBatch: 100_000_000,
            priorityTxMaxPubdata: 100_000,
            minimalL2GasPrice: 450_000_000
        });
        klasmaZkEVMAdmin.changeFeeParams(newFeeParams);
    }

    function test_setTokenMultiplier_nonOracleorAdmin_shouldrevert() public {
        address user = makeAddr("sender");
        vm.deal(user, 1 ether);
        vm.startPrank(user);
        vm.expectRevert();
        klasmaZkEVMAdmin.setTokenMultiplier(1,1);
    }

    function test_setTokenMultiplier_admin_success() public {
        vm.deal(admin, 1 ether);
        vm.startPrank(admin);
        klasmaZkEVMAdmin.setTokenMultiplier(1,1);
    }

    function test_setTokenMultiplier_oracle_success() public {
        address user = makeAddr("sender");
        vm.deal(user, 1 ether);
        vm.startPrank(admin);
        klasmaZkEVMAdmin.setOracle(user);
        vm.startPrank(user);
        klasmaZkEVMAdmin.setTokenMultiplier(1,1);
    }

    function test_setPubdataPricingMode_nonadmin_shouldrevert() public {
        address user = makeAddr("sender");
        vm.deal(user, 1 ether);
        vm.startPrank(user);
        vm.expectRevert();
        klasmaZkEVMAdmin.setPubdataPricingMode(PubdataPricingMode.Validium);
    }

    function test_setPubdataPricingMode_admin_success() public {
        vm.deal(admin, 1 ether);
        vm.startPrank(admin);
        klasmaZkEVMAdmin.setPubdataPricingMode(PubdataPricingMode.Validium);
    }

    function test_setTransactionFilterer_nonadmin_shouldrevert() public {
        address user = makeAddr("sender");
        vm.deal(user, 1 ether);
        vm.startPrank(user);
        vm.expectRevert();
        klasmaZkEVMAdmin.setTransactionFilterer(address(0));
    }

    function test_setTransactionFilterer_admin_success() public {
        vm.deal(admin, 1 ether);
        vm.startPrank(admin);
        klasmaZkEVMAdmin.setTransactionFilterer(address(0));
    }

    function test_freezeDiamond_nonadmin_shouldrevert() public {
        address user = makeAddr("sender");
        vm.deal(user, 1 ether);
        vm.startPrank(user);
        vm.expectRevert();
        klasmaZkEVMAdmin.freezeDiamond();
    }

    function test_freezeDiamond_admin_success() public {
        vm.deal(admin, 1 ether);
        vm.startPrank(admin);
        klasmaZkEVMAdmin.freezeDiamond();
    }

    function test_unfreezeDiamond_nonadmin_shouldrevert() public {
        address user = makeAddr("sender");
        vm.deal(user, 1 ether);
        vm.startPrank(user);
        vm.expectRevert();
        klasmaZkEVMAdmin.freezeDiamond();
    }

    function test_unfreezeDiamond_admin_success() public {
        vm.deal(admin, 1 ether);
        vm.startPrank(admin);
        klasmaZkEVMAdmin.freezeDiamond();
    }

}
