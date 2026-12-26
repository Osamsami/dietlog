/// A missing session never grants access to cached records.
bool ownsRecord(String? activeId, String? recordId) =>
    activeId != null && activeId.trim().isNotEmpty && activeId == recordId;
