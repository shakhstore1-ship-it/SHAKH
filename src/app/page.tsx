const capabilities = [
  "Marketplace & stores",
  "Orders & checkout",
  "Captain delivery",
  "IQD wallets & ledger",
  "Referral rewards",
  "Merchant top-ups",
  "Daily order printing",
  "Kurdish · العربية · English"
];

export default function HomePage() {
  return (
    <main style={{ maxWidth: 1120, margin: "0 auto", padding: "72px 24px" }}>
      <header style={{ display: "flex", alignItems: "center", gap: 12 }}>
        <div aria-hidden style={{ width: 44, height: 44, borderRadius: 14, background: "var(--shakh-orange)" }} />
        <strong style={{ fontSize: 24, letterSpacing: 1.5 }}>SHAKH</strong>
      </header>
      <section style={{ padding: "80px 0 48px", maxWidth: 760 }}>
        <p style={{ color: "var(--shakh-orange)", fontWeight: 700 }}>MARKETPLACE · DELIVERY · COMMUNITY</p>
        <h1 style={{ fontSize: "clamp(42px, 7vw, 76px)", lineHeight: 1.04, margin: "16px 0" }}>
          Your city. Your stores. One SHAKH.
        </h1>
        <p style={{ color: "var(--shakh-muted)", fontSize: 19, lineHeight: 1.7 }}>
          A unified marketplace and delivery experience designed for Iraq, with local commerce,
          trusted delivery, and transparent IQD accounting.
        </p>
      </section>
      <section aria-label="Platform modules" style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(220px, 1fr))", gap: 14 }}>
        {capabilities.map((item) => (
          <div key={item} style={{ background: "var(--shakh-surface)", border: "1px solid #e5e7eb", borderRadius: 16, padding: 20, fontWeight: 650 }}>
            {item}
          </div>
        ))}
      </section>
      <footer style={{ marginTop: 64, color: "var(--shakh-muted)", fontSize: 13 }}>
        SHAKH foundation · implementation in progress
      </footer>
    </main>
  );
}
