# Interview Question Bank: Agentic Support Command Center

Use these prompts for spoken practice. Give a 60–120 second structured answer, then support it with a file, test, diagram, calculation or runbook from the repository. Never invent production scale or accuracy.

1. **What user problem and measurable outcome does this solve?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
2. **What is the most important domain invariant and where is it enforced?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
3. **Trace one request end to end.** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
4. **Which work is synchronous and which should be asynchronous?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
5. **How are retries made idempotent?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
6. **What is the system of record and which stores are rebuildable projections?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
7. **How is tenant/object authorization enforced?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
8. **How are secrets and workload identities managed?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
9. **What fails when the AI provider is slow or unavailable?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
10. **How do you separate software tests from AI evaluation?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
11. **Why are task success, tool accuracy, escalation precision, approval bypass rate, turns, latency and cost useful?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
12. **How do you version models, prompts, schemas and data?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
13. **How do you detect and stop prompt injection or unsafe output?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
14. **What telemetry diagnoses a p99 latency regression?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
15. **Which SLO and alert would you choose first?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
16. **How do you estimate peak concurrency and storage?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
17. **Where is the dominant cost and how is it bounded?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
18. **What is the AWS architecture and Azure equivalent?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
19. **How would you perform a zero-downtime migration?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
20. **How do canary and rollback work across code and model changes?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
21. **What data is sensitive and what is the deletion path?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
22. **How do backup restore and index rebuild differ?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
23. **What happens with duplicate or out-of-order events?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
24. **When would you split the modular monolith?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
25. **What would you implement in the next two weeks?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
26. **Which claim is demonstrated locally versus only designed for production?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
27. **How would you load test safely?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
28. **How do humans review or override decisions?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
29. **Which trade-off would change at 100× scale?** Answer with requirements, concrete design, trade-off, failure behavior and measurement.
30. **Describe one incident and its first safe mitigation.** Answer with requirements, concrete design, trade-off, failure behavior and measurement.

## Whiteboard exercise

Redesign `case creation → classification → plan → tool selection → policy check → approval gate → execution → audit → resolution` for two regions and 100× traffic. State assumptions; estimate throughput/concurrency/storage; draw trust boundaries and systems of record; explain consistency, queues, idempotency, observability, evaluation, deployment and disaster recovery. Finish with the first three experiments you would run rather than pretending estimates are facts.
