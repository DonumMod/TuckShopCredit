// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ShopCredit
 * @notice Simple on-chain IOU / informal credit for small retailers on Avalanche Fuji.
 *         Create IOU, customer acknowledges, accept partial repayments, auto-close when settled.
 * @dev Prototype for Avalanche Uncharted Mini Hackathon
 */
contract ShopCredit {
    // ============ Types ============
    enum Status { PendingAck, Active, Settled, Cancelled }

    struct IOU {
        address retailer;
        address customer;
        uint256 principal;        // original amount owed
        uint256 remaining;
        uint256 createdAt;
        uint256 acknowledgedAt;
        Status status;
        string description;       // e.g. "groceries 12 Nov", "airtime + bread"
    }

    // ============ State ============
    uint256 public nextIouId;
    mapping(uint256 => IOU) public ious;
    mapping(address => uint256[]) public retailerIous;
    mapping(address => uint256[]) public customerIous;

    // ============ Events ============
    event IOUCreated(
        uint256 indexed iouId,
        address indexed retailer,
        address indexed customer,
        uint256 amount,
        string description
    );
    event IOUAcknowledged(uint256 indexed iouId, address indexed customer);
    event PartialRepayment(
        uint256 indexed iouId,
        address indexed payer,
        uint256 amount,
        uint256 newRemaining
    );
    event IOUSettled(uint256 indexed iouId);
    event IOUCancelled(uint256 indexed iouId, string reason);

    // ============ Errors ============
    error NotRetailer();
    error NotCustomer();
    error InvalidStatus();
    error ZeroAddress();
    error ZeroAmount();
    error Overpayment();

    modifier onlyRetailer(uint256 iouId) {
        if (msg.sender != ious[iouId].retailer) revert NotRetailer();
        _;
    }

    modifier onlyCustomer(uint256 iouId) {
        if (msg.sender != ious[iouId].customer) revert NotCustomer();
        _;
    }

    // ============ Core ============

    /**
     * @notice Retailer creates an IOU for a customer.
     */
    function createIOU(
        address customer,
        uint256 amount,
        string calldata description
    ) external returns (uint256 iouId) {
        if (customer == address(0)) revert ZeroAddress();
        if (amount == 0) revert ZeroAmount();

        iouId = nextIouId++;
        ious[iouId] = IOU({
            retailer: msg.sender,
            customer: customer,
            principal: amount,
            remaining: amount,
            createdAt: block.timestamp,
            acknowledgedAt: 0,
            status: Status.PendingAck,
            description: description
        });

        retailerIous[msg.sender].push(iouId);
        customerIous[customer].push(iouId);

        emit IOUCreated(iouId, msg.sender, customer, amount, description);
    }

    /**
     * @notice Customer acknowledges the debt (on-chain signature of agreement).
     */
    function acknowledge(uint256 iouId) external onlyCustomer(iouId) {
        IOU storage i = ious[iouId];
        if (i.status != Status.PendingAck) revert InvalidStatus();

        i.status = Status.Active;
        i.acknowledgedAt = block.timestamp;
        emit IOUAcknowledged(iouId, msg.sender);
    }

    /**
     * @notice Customer (or anyone) makes a partial or full repayment.
     *         Value sent reduces remaining. Excess is refunded.
     */
    function repay(uint256 iouId) external payable {
        IOU storage i = ious[iouId];
        if (i.status != Status.Active) revert InvalidStatus();
        if (msg.value == 0) revert ZeroAmount();

        uint256 pay = msg.value;
        if (pay > i.remaining) {
            // refund excess
            uint256 excess = pay - i.remaining;
            pay = i.remaining;
            (bool refundOk, ) = msg.sender.call{value: excess}("");
            require(refundOk, "Excess refund failed");
        }

        i.remaining -= pay;

        // Forward payment to retailer
        (bool ok, ) = i.retailer.call{value: pay}("");
        require(ok, "Payment to retailer failed");

        emit PartialRepayment(iouId, msg.sender, pay, i.remaining);

        if (i.remaining == 0) {
            i.status = Status.Settled;
            emit IOUSettled(iouId);
        }
    }

    /**
     * @notice Retailer can cancel a pending (not yet acknowledged) IOU.
     */
    function cancelPending(uint256 iouId, string calldata reason) external onlyRetailer(iouId) {
        IOU storage i = ious[iouId];
        if (i.status != Status.PendingAck) revert InvalidStatus();
        i.status = Status.Cancelled;
        emit IOUCancelled(iouId, reason);
    }

    // ============ Views ============

    function getIOU(uint256 iouId) external view returns (IOU memory) {
        return ious[iouId];
    }

    function getRetailerIous(address retailer) external view returns (uint256[] memory) {
        return retailerIous[retailer];
    }

    function getCustomerIous(address customer) external view returns (uint256[] memory) {
        return customerIous[customer];
    }

    receive() external payable {}
}
