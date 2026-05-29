import Debug "mo:base/Debug";
import Time "mo:base/Time";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Array "mo:base/Array";
import Principal "mo:base/Principal";

actor DBank {

  // ── Core State ──────────────────────────────────────────────
  stable var currentValue : Float = 3000;
  stable var startTime : Int = Time.now();
  stable var isFrozen : Bool = false;

  // ── Transaction History ──────────────────────────────────────
  type Transaction = {
    txType     : Text;
    amount     : Float;
    timestamp  : Int;
  };

  stable var transactions : [Transaction] = [];

  private func logTransaction(txType : Text, amount : Float) {
    let tx : Transaction = {
      txType    = txType;
      amount    = amount;
      timestamp = Time.now();
    };
    transactions := Array.append(transactions, [tx]);
  };

  // ── Deposit ──────────────────────────────────────────────────
  public func topUp(amount : Float) : async () {
    assert(not isFrozen);
    assert(amount > 0);
    currentValue += amount;
    logTransaction("DEPOSIT", amount);
    Debug.print("Deposit: " # debug_show(currentValue));
  };

  // ── Withdraw ─────────────────────────────────────────────────
  public func withdraw(amount : Float) : async Text {
    assert(not isFrozen);
    assert(amount > 0);
    if (currentValue >= amount) {
      currentValue -= amount;
      logTransaction("WITHDRAWAL", amount);
      Debug.print("Withdrawal: " # debug_show(currentValue));
      return "Success";
    } else {
      return "Insufficient funds";
    }
  };

  // ── Get Balance ───────────────────────────────────────────────
  public query func getBalance() : async Float {
    return currentValue;
  };

  // ── Compound Interest ─────────────────────────────────────────
  public func compound() : async () {
    assert(not isFrozen);
    let currentTime : Int = Time.now();
    let timeElapsed : Int = currentTime - startTime;
    let timeElapsedSeconds : Float = Float.fromInt(timeElapsed) / 1_000_000_000.0;
    currentValue := currentValue * Float.pow(1.01, timeElapsedSeconds);
    startTime := currentTime;
    logTransaction("COMPOUND", currentValue);
  };

  // ── Transfer to Another Principal ────────────────────────────
  type TransferRecord = {
    to        : Text;
    amount    : Float;
    timestamp : Int;
  };

  stable var transferHistory : [TransferRecord] = [];

  public func transfer(to : Principal, amount : Float) : async Text {
    assert(not isFrozen);
    assert(amount > 0);
    if (currentValue >= amount) {
      currentValue -= amount;
      let record : TransferRecord = {
        to        = Principal.toText(to);
        amount    = amount;
        timestamp = Time.now();
      };
      transferHistory := Array.append(transferHistory, [record]);
      logTransaction("TRANSFER", amount);
      return "Transferred " # debug_show(amount) # " to " # Principal.toText(to);
    } else {
      return "Insufficient funds for transfer";
    }
  };

  // ── Transaction History ───────────────────────────────────────
  public query func getTransactionHistory() : async [Transaction] {
    return transactions;
  };

  public query func getTransferHistory() : async [TransferRecord] {
    return transferHistory;
  };

  // ── Freeze / Unfreeze Account ─────────────────────────────────
  public func freezeAccount() : async () {
    isFrozen := true;
    Debug.print("Account frozen");
  };

  public func unfreezeAccount() : async () {
    isFrozen := false;
    Debug.print("Account unfrozen");
  };

  public query func getAccountStatus() : async Text {
    if (isFrozen) { return "FROZEN" } else { return "ACTIVE" };
  };

}