import { useEffect, useState } from "react";
import { dbank_backend } from "../../declarations/dbank_backend";

function App() {
  const [balance, setBalance] = useState(0);
  const [amount, setAmount] = useState("");
  const [status, setStatus] = useState("");
  const [transactions, setTransactions] = useState([]);

  async function loadData() {
    try {
      const bal = await dbank_backend.getBalance();
      const stat = await dbank_backend.getAccountStatus();
      const txs = await dbank_backend.getTransactionHistory();

      setBalance(Number(bal));
      setStatus(stat);
      setTransactions(txs);
    } catch (err) {
      console.error(err);
    }
  }

  useEffect(() => {
    loadData();
  }, []);

  async function deposit() {
    if (!amount) return;

    try {
      await dbank_backend.topUp(Number(amount));
      setAmount("");
      loadData();
    } catch (err) {
      console.error(err);
    }
  }

  async function withdraw() {
    if (!amount) return;

    try {
      await dbank_backend.withdraw(Number(amount));
      setAmount("");
      loadData();
    } catch (err) {
      console.error(err);
    }
  }

  async function compound() {
    try {
      await dbank_backend.compound();
      loadData();
    } catch (err) {
      console.error(err);
    }
  }

  async function freeze() {
    try {
      await dbank_backend.freezeAccount();
      loadData();
    } catch (err) {
      console.error(err);
    }
  }

  async function unfreeze() {
    try {
      await dbank_backend.unfreezeAccount();
      loadData();
    } catch (err) {
      console.error(err);
    }
  }

  return (
    <div className="app">
      <section className="hero">
        <div className="header">
          <img src="/logo2.png" alt="Dbank Logo" className="logo" />
          <h1 className="brand">Dbank</h1>
        </div>

        <div className="hero-content">
          <div className="left">
            <h1 className="hero-title">
              Decentralized
              <br />
              Banking For
              <br />
              Everyone
            </h1>

            <p className="hero-text">
              Store, transfer and grow your digital assets securely
              on the Internet Computer blockchain.
            </p>

            
          </div>

          <div className="dashboard-card">
            <div className="balance">
              <h2>Current Balance</h2>
              <h1>₹{balance.toFixed(2)}</h1>
            </div>

            <div className="status">
              <h3>Account Status</h3>
              <h2>{status}</h2>
            </div>

            <div className="actions">
              <input
                type="number"
                placeholder="Enter Amount"
                value={amount}
                onChange={(e) => setAmount(e.target.value)}
              />

              <button className="action-btn" onClick={deposit}>
                Deposit
              </button>

              <button className="action-btn" onClick={withdraw}>
                Withdraw
              </button>

              <button className="action-btn" onClick={compound}>
                Compound
              </button>

              <button className="action-btn" onClick={freeze}>
                Freeze
              </button>

              <button className="action-btn" onClick={unfreeze}>
                Unfreeze
              </button>
            </div>
          </div>
        </div>
      </section>

      <section className="transactions">
        <h2>Recent Transactions</h2>

        {transactions.length === 0 ? (
          <p>No transactions yet</p>
        ) : (
          transactions.map((tx, index) => (
            <div className="tx" key={index}>
              <span>{tx.txType}</span>
              <span>₹{Number(tx.amount).toFixed(2)}</span>
            </div>
          ))
        )}
      </section>
    </div>
  );
}

export default App;