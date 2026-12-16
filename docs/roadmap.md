# Roadmap

Current release: PosSwift 1.1.0 on Android and Windows.

## Work in progress

The following features are documented in an implementation plan. They will be released only after privacy review and testing on target devices in English, French and Arabic.

### On-device AI assistant

1. **Supplier invoice import.** Read a supplier invoice from a photo or PDF, propose draft lines, and check the totals in code. A person reviews each field next to the source image before anything is saved.
2. **Reorder suggestions and alerts.** Classical forecasting proposes reorder quantities, and the assistant explains them.
3. **Ask your store.** Answers to sales questions come from fixed, read-only queries. The database computes each figure, and the model explains it.
4. **Help assistant.** Answers to questions about how to use the app, drawn from the product's own feature catalogue.
5. **Fuzzy product search.** Finds products when the spelling differs, including Arabic and French transliteration, used only where normal search finds nothing.
6. **Voice entry.** Spoken input for the counter, running on the device.

### Design principles

- All AI runs on the device. Sales data is not sent to a model server.
- Nothing on the payment path depends on AI. No AI output changes a price, a total, a tax line or a stock level without a person confirming it.
- Models describe and suggest. Code computes the figures.
- Each feature ships behind a flag and is tested in all three languages before release.
