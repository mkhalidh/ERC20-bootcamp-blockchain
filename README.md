# KhalidCoin ERC20 & Token Airdrop

This blockchain bootcamp project contains a custom ERC-20 token named **Khalid Coin (KHC)** and an owner-controlled contract for distributing tokens to multiple addresses in one transaction.

The contracts use Solidity `0.8.20` and OpenZeppelin Contracts `5.4.0`.

## Project Flow

```mermaid
flowchart TD
    A([Deployer / Owner]) -->|Deploys| B[KhalidCoin]
    B -->|Mints 1,000,000 KHC| A
    A -->|Mint, pause, unpause, freeze| B
    A -->|Deploys with KhalidCoin address| C[TokenAirdrop]
    A -->|Transfers KHC for distribution| C
    A -->|Calls airdrop| C
    C -->|Safe ERC20 transfers| D([Recipient 1])
    C -->|Safe ERC20 transfers| E([Recipient 2])
    C -->|Safe ERC20 transfers| F([Recipient N])
    A -->|Withdraws unused tokens| C
```

## Main Features

### KhalidCoin

- ERC-20 name: `Khalid Coin`
- ERC-20 symbol: `KHC`
- Decimals: `18` (OpenZeppelin default)
- Initial supply: `1,000,000 KHC`
- The initial supply is minted to the deployer.
- The owner can mint additional tokens.
- Token holders can burn their own tokens.
- Approved spenders can burn tokens through `burnFrom()`.
- The owner can pause and unpause token operations.
- The owner can freeze and unfreeze accounts.

### TokenAirdrop

- Works with KhalidCoin or another compatible ERC-20 token.
- Stores the token address as an immutable value.
- Only the owner can perform an airdrop.
- Distributes different amounts to multiple receivers in one transaction.
- Uses OpenZeppelin `SafeERC20` for token transfers.
- Validates that receiver and amount arrays have the same length.
- Allows the owner to withdraw unused tokens.

## How the System Works

1. Deploy `KhalidCoin`.
2. The deployer becomes the owner and receives `1,000,000 KHC`.
3. Deploy `TokenAirdrop` with the KhalidCoin contract address.
4. Transfer the required KHC amount to the TokenAirdrop contract.
5. Call `airdrop()` with matching receiver and amount arrays.
6. The contract safely transfers each amount to its receiver.
7. The owner can recover unused tokens through `withdrawRemaining()`.

## Contract Details

### `contracts/KhalidCoin.sol`

`KhalidCoin` combines OpenZeppelin's `ERC20`, `Ownable`, `ERC20Burnable`, and `ERC20Pausable` contracts.

| Component | Purpose |
| --- | --- |
| `INITIAL_SUPPLY` | Defines the initial supply as one million tokens with 18 decimals. |
| `frozenAccounts` | Records whether an address is frozen. |
| `constructor()` | Sets the token name and symbol, assigns ownership, and mints the initial supply. |
| `mint(to, amount)` | Lets only the owner create additional tokens. |
| `pause()` | Lets only the owner pause token balance updates. |
| `unpause()` | Lets only the owner resume token operations. |
| `freezeAccount(account)` | Prevents a selected account from sending or burning tokens. |
| `unfreezeAccount(account)` | Removes the frozen status from an account. |
| `_update(from, to, value)` | Applies pause and sender-freeze checks before balances change. |

### `contracts/TokenAirdrop.sol`

`TokenAirdrop` holds ERC-20 tokens and distributes them under owner control.

| Component | Purpose |
| --- | --- |
| `token` | Immutable reference to the ERC-20 token being distributed. |
| `constructor(tokenAddress)` | Validates and stores the token address, then assigns ownership to the deployer. |
| `airdrop(receivers, amounts)` | Safely sends each amount to the corresponding receiver. Only the owner can call it. |
| `withdrawRemaining(amount)` | Sends unused tokens from the airdrop contract back to its owner. |

## Project Structure

| File or folder | Purpose |
| --- | --- |
| `contracts/KhalidCoin.sol` | Main ERC-20 token contract with minting, burning, pausing, and account freezing. |
| `contracts/TokenAirdrop.sol` | Owner-controlled batch token distribution contract. |
| `.deps/` | OpenZeppelin `5.4.0` contracts and Remix dependency-resolution metadata. |
| `.states/` | Saved Remix virtual-machine state. |
| `artifacts/` | Generated ABIs, bytecode, metadata, and compiler build information. |
| `.prettierrc.json` | Formatting configuration for Solidity and other project files. |
| `remix.config.json` | Remix workspace permissions, validation, network, and feature configuration. |
| `README.md` | Project overview, contract documentation, and usage instructions. |

## OpenZeppelin Contracts Used

| Contract | Usage |
| --- | --- |
| `ERC20` | Standard token balances, transfers, allowances, and metadata. |
| `Ownable` | Restricts administrative functions to the owner. |
| `ERC20Burnable` | Allows token burning. |
| `ERC20Pausable` | Allows the owner to pause token balance updates. |
| `IERC20` | Standard token interface used by the airdrop contract. |
| `SafeERC20` | Performs checked ERC-20 transfers. |

## Deploy and Use in Remix

### 1. Compile

1. Open the project in Remix.
2. Select Solidity compiler `0.8.20` or a compatible `0.8.x` version.
3. Compile `contracts/KhalidCoin.sol`.
4. Compile `contracts/TokenAirdrop.sol`.

### 2. Deploy KhalidCoin

1. Select `KhalidCoin` in the deployment panel.
2. Deploy the contract without constructor arguments.
3. Copy the deployed KhalidCoin address.

### 3. Deploy TokenAirdrop

1. Select `TokenAirdrop`.
2. Enter the deployed KhalidCoin address as `tokenAddress`.
3. Deploy the contract.

### 4. Fund the Airdrop Contract

Call `transfer()` on KhalidCoin:

- `to`: TokenAirdrop contract address
- `value`: Number of token units to distribute

KHC uses 18 decimals, so `100 KHC` equals:

```text
100000000000000000000
```

### 5. Distribute Tokens

Call `airdrop()` with equal-length arrays:

```text
receivers: ["0xReceiver1", "0xReceiver2"]
amounts:   [10000000000000000000, 20000000000000000000]
```

This example sends `10 KHC` to the first receiver and `20 KHC` to the second receiver.

## Important Behavior

- Administrative functions are restricted with `onlyOwner`.
- The airdrop contract must already hold enough tokens before `airdrop()` is called.
- Pausing KhalidCoin blocks transfers, minting, and burning until the owner unpauses it.
- The current freeze check blocks a frozen address when it is the token sender. A frozen address can still receive tokens.
- Large airdrop arrays consume more gas and may exceed a network's transaction gas limit.

## License

This project is licensed under the MIT License, as declared in the Solidity source files.
