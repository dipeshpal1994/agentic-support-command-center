"use client";

import { FormEvent, useState } from "react";

const sample = `{"customer_id":"cust-42","subject":"Refund delayed","description":"Refund has not arrived after 10 days","priority":"high"}`;

export default function Home() {
  const [payload, setPayload] = useState(sample);
  const [result, setResult] = useState("Run a request to inspect the response.");
  const [loading, setLoading] = useState(false);

  async function submit(event: FormEvent) {
    event.preventDefault();
    setLoading(true);
    try {
      const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:8000"}/v1/cases`, {
        method: "POST",
        headers: { "content-type": "application/json", "x-api-key": "local-development-key" },
        body: payload,
      });
      const body = await response.json();
      setResult(JSON.stringify(body, null, 2));
    } catch (error) {
      setResult(JSON.stringify({ error: String(error) }, null, 2));
    } finally { setLoading(false); }
  }

  return <main>
    <header><span className="badge">AI PORTFOLIO</span><h1>Agentic Customer Support Command Center</h1><p>Tool-using support agents with planning, policy checks, human approval, audit trails, and safe execution.</p></header>
    <section className="grid">
      <form className="card" onSubmit={submit}>
        <h2>API Workbench</h2><label htmlFor="payload">JSON request</label>
        <textarea id="payload" value={payload} onChange={event => setPayload(event.target.value)} rows={15} />
        <button disabled={loading}>{loading ? "Running…" : "Create Support Case"}</button>
      </form>
      <article className="card"><h2>Result</h2><pre>{result}</pre></article>
    </section>
    <section className="card architecture"><h2>Production design</h2><p>FastAPI, Next.js, LangGraph-style state machines, tool calling, human approval, audit, policy engines, event workflows.</p><p><strong>AWS:</strong> Bedrock, ECS Fargate, Step Functions, EventBridge, SQS, DynamoDB, KMS, CloudWatch.</p><p><strong>Azure:</strong> Azure OpenAI, Container Apps, Durable Functions, Service Bus, Cosmos DB, Key Vault, Azure Monitor.</p></section>
  </main>;
}
