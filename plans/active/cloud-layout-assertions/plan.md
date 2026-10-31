# Fix Cloud layout test failures

Preserve all rotation, mode, visibility, interaction and session assertions. Replace exact accessibility CGRect comparisons with component comparisons accurate to half a point. No production behavior changes or disabled tests. Verify the full local gate and actual Cloud results.
