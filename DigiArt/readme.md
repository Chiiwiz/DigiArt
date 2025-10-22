# Digital Art Gallery Smart Contract

A Clarity smart contract for managing a digital art gallery on the Stacks blockchain. This contract enables artists to mint, manage, and control access to their digital artworks.

## Features

- **Mint Artwork**: Create new artwork entries with title and dimensions
- **Modify Artwork**: Update artwork details (title and dimensions)
- **Transfer Ownership**: Transfer artwork to a new artist
- **Access Control**: Manage viewer permissions for individual artworks
- **Remove Artwork**: Delete artwork from the gallery
- **Query Functions**: Retrieve artwork details and gallery statistics

## Constants

- `gallery-curator`: The contract deployer's address
- Error codes:
  - `err-curator-only` (u100): Curator-only operation
  - `err-artwork-missing` (u101): Artwork not found
  - `err-artwork-duplicate` (u102): Artwork already exists
  - `err-invalid-title` (u103): Invalid title format
  - `err-invalid-dimensions` (u104): Invalid dimensions
  - `err-not-authorized` (u105): Unauthorized operation

## Data Storage

### Artwork Structure
```clarity
{
  artist: principal,
  title: (string-ascii 64),
  dimensions: uint,
  minted-at: uint,
  access-rights: { viewer: principal, can-view: bool }
}
```

## Public Functions

### `mint-artwork`
```clarity
(mint-artwork (title (string-ascii 64)) (dimensions uint))
```
Mints a new artwork with the specified title and dimensions.

**Parameters:**
- `title`: Artwork title (1-64 ASCII characters)
- `dimensions`: Artwork dimensions (1-999,999,999)

**Returns:** `(ok artwork-id)` or error

**Example:**
```clarity
(contract-call? .gallery mint-artwork "Sunset Dreams" u1920)
```

### `modify-artwork`
```clarity
(modify-artwork (artwork-id uint) (updated-title (string-ascii 64)) (updated-dimensions uint))
```
Updates an existing artwork's title and dimensions. Only the artist can modify their artwork.

**Parameters:**
- `artwork-id`: ID of the artwork to modify
- `updated-title`: New title
- `updated-dimensions`: New dimensions

**Returns:** `(ok true)` or error

### `remove-artwork`
```clarity
(remove-artwork (artwork-id uint))
```
Deletes an artwork from the gallery. Only the artist can remove their artwork.

**Parameters:**
- `artwork-id`: ID of the artwork to remove

**Returns:** `(ok true)` or error

### `transfer-artwork`
```clarity
(transfer-artwork (artwork-id uint) (new-artist principal))
```
Transfers artwork ownership to a new artist.

**Parameters:**
- `artwork-id`: ID of the artwork to transfer
- `new-artist`: Principal address of the new owner

**Returns:** `(ok true)` or error

### `authorize-viewer`
```clarity
(authorize-viewer (artwork-id uint) (can-view bool) (viewer principal))
```
Grants or updates viewing permissions for a specific viewer.

**Parameters:**
- `artwork-id`: ID of the artwork
- `can-view`: Permission status (true/false)
- `viewer`: Principal address of the viewer

**Returns:** `(ok true)` or error

### `revoke-viewer`
```clarity
(revoke-viewer (artwork-id uint) (can-view bool) (viewer principal))
```
Revokes or updates viewing permissions for a specific viewer.

**Parameters:**
- `artwork-id`: ID of the artwork
- `can-view`: Permission status (true/false)
- `viewer`: Principal address of the viewer

**Returns:** `(ok true)` or error

## Read-Only Functions

### `get-total-artworks`
```clarity
(get-total-artworks)
```
Returns the total number of artworks minted.

**Returns:** `(ok uint)`

### `get-artwork-details`
```clarity
(get-artwork-details (artwork-id uint))
```
Retrieves complete details of a specific artwork.

**Parameters:**
- `artwork-id`: ID of the artwork

**Returns:** `(ok artwork-data)` or `err-artwork-missing`

## Validation Rules

- **Title**: Must be 1-64 ASCII characters
- **Dimensions**: Must be between 1 and 999,999,999
- **Authorization**: Only artwork owners can modify, transfer, or delete their artworks
- **Access Control**: Only artwork owners can manage viewer permissions

## Usage Example

```clarity
;; Mint a new artwork
(contract-call? .gallery mint-artwork "Digital Landscape" u2560)

;; Get artwork details
(contract-call? .gallery get-artwork-details u1)

;; Transfer artwork
(contract-call? .gallery transfer-artwork u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Authorize a viewer
(contract-call? .gallery authorize-viewer u1 true 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)

;; Get total artworks
(contract-call? .gallery get-total-artworks)
```

## Security Considerations

- Only artwork owners can modify, transfer, or delete their pieces
- The contract uses assertion-based validation for all inputs
- Access rights are stored per artwork but currently only support a single viewer
- No curator-specific functions are implemented despite the curator constant
