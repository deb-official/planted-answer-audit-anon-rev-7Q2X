# Anonymity review

The artifact was scrubbed for author names, usernames, institution names, public repository and archive links,
machine-specific home and cluster paths, project names and commit identifiers. Pseudonymous commit identifiers preserve
format and cross-file consistency. Where scrubbing changed bytes, the affected raw-data MD5 lists, v12 admission hashes,
reader MD5 checks, v5/v6 code fingerprints and file manifest were recomputed.

The packaging scripts containing identity substitution rules were removed, and three cluster-script filenames were
renamed. Scheduler files and generic home paths are included in text scrubbing. Git metadata, local reproduction outputs
and editor metadata are excluded.

`anonymity_report.json` is the residual machine scan. Its remaining matches were reviewed and are scientific content,
not development-tool or author references:

- Names such as Claude, Opus, Fable and Kimi occur as entities in Wikidata/PopQA, problem text and model replies.
- Anthropic occurs as a model/provider name in the ClashEval record and as a pinned Python package name in environment
  locks.
- The manifest can contain short accidental substrings inside random-looking file hashes.

Those scientific strings are retained to preserve the experimental record and its reproducibility. No public source
repository, author-owned URL or author-identifying Git history is linked from this anonymous artifact. The separate
raw-data record uses the pseudonym "Anonymous Authors"; the artifact prints its direct download URL without a DOI.
