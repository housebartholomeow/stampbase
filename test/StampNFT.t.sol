// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/StampNFT.sol";

contract StampNFTTest is Test {
    StampNFT public stamp;

    // Kita buat alamat dompet samaran/simulasi untuk tes
    address public organizer = address(0x1111);
    address public alice = address(0x2222);
    address public bob = address(0x3233);

    // Fungsi setUp akan otomatis berjalan DULUAN sebelum setiap tes dimulai
    function setUp() public {
        // Kita simulasikan bahwa 'organizer' adalah orang yang men-deploy kontrak ini
        vm.prank(organizer);
        stamp = new StampNFT(organizer);
    }

    // TES 1: Memastikan nama dan simbol NFT kita sudah benar sesuai constructor
    function test_MetadataKontrakBenar() public view {
        assertEq(stamp.name(), "StampBase Token");
        assertEq(stamp.symbol(), "STAMP");
    }

    // TES 2: Memastikan hanya Organizer yang bisa nge-mint stempel
    function test_OrganizerBisaMintKeAlice() public {
        // vm.prank artinya: "Foundry, tolong pura-pura transaksi berikutnya dilakukan oleh organizer"
        vm.prank(organizer);
        stamp.mint(alice);

        // Kita cek, apakah saldo NFT di dompet Alice sekarang bernilai 1?
        assertEq(stamp.balanceOf(alice), 1);
        // Kita cek, apakah pemilik dari NFT ID ke-0 adalah Alice?
        assertEq(stamp.ownerOf(0), alice);
    }

    // TES 3: Memastikan orang lain (bukan admin) GAGAL kalau mencoba nge-mint sendiri
    function test_OrangLainGagalMint() public {
        // Alice mencoba memanggil fungsi mint untuk dirinya sendiri
        vm.prank(alice);
        
        // Kita beri tahu Foundry: "Transaksi di bawah ini HARUS ERROR/REVERT"
        // Jika di bawah ini ternyata sukses, maka testing-nya justru akan dianggap GAGAL.
        vm.expectRevert();
        stamp.mint(alice);
    }

    // TES 4: Memastikan Token ini bertipe Soulbound (Gagal jika ditransfer!)
    function test_GagalTransferSoulbound() public {
        // 1. Organizer mint stempel ke Alice terlebih dahulu
        vm.prank(organizer);
        stamp.mint(alice);

        // 2. Alice mencoba mengirim stempel miliknya (ID 0) ke Bob
        vm.prank(alice);
        vm.expectRevert(); // Transaksi ini WAJIB gagal karena terkunci soulbound!
        stamp.transferFrom(alice, bob, 0);
    }
}