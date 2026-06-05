// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Mengimpor standar NFT ERC-721 dan pengaman hak akses (Ownable) dari OpenZeppelin
import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract StampNFT is ERC721, Ownable {
    
    // Variabel untuk melacak ID NFT berikutnya (seperti auto-increment ID di database)
    uint256 private _nextTokenId;

    // Constructor: Menentukan nama NFT, simbol, dan siapa pemilik (admin) kontrak ini
    constructor(address initialOwner) 
        ERC721("StampBase Token", "STAMP") 
        Ownable(initialOwner) 
    {}

    /**
     * @notice Fungsi untuk mencetak 1 stempel ke 1 alamat dompet peserta
     * @dev Hanya bisa dipanggil oleh Pemilik Kontrak (onlyOwner) / Organizer
     */
    function mint(address to) public onlyOwner {
        uint256 tokenId = _nextTokenId++;
        _safeMint(to, tokenId);
    }

    /**
     * @notice Fungsi untuk mencetak banyak stempel sekaligus (Batch Mint)
     * @param toAddresses Array berisi kumpulan alamat dompet peserta
     */
    function batchMint(address[] calldata toAddresses) public onlyOwner {
        for (uint256 i = 0; i < toAddresses.length; i++) {
            mint(toAddresses[i]);
        }
    }

    /**
     * @dev Logika Pengunci Soulbound.
     * Fungsi _update adalah gerbang utama OpenZeppelin v5 untuk segala jenis perpindahan token.
     * Kita menolak (revert) transaksi jika terjadi transfer antar dompet.
     */
    function _update(
        address to, 
        uint256 tokenId, 
        address auth
    ) internal override returns (address) {
        // Mencari tahu siapa pemilik token saat ini sebelum update
        address from = _ownerOf(tokenId);
        
        // JIKA 'from' bukan alamat 0x0 (artinya token sudah ada, dan sekarang mau DIPINDAHKAN/DITRANSFER)
        // MAKA kita gagalkan transaksinya dengan memunculkan pesan error!
        if (from != address(0)) {
            revert("StampBase: Token is Soulbound and cannot be transferred");
        }
        
        // Jika lolos (artinya ini proses Minting baru dari alamat 0x0), jalankan fungsi aslinya
        return super._update(to, tokenId, auth);
    }
}