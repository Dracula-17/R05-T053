# R05-T053 Notes — ocr-numbers Gap Analysis

## Task
Find a behaviour gap in the 18 ocr-numbers tests, demonstrate it with mutants, and close it with a new track-only test.

## Mutants Created

| Mutant | Description | Before new test | After new test |
|--------|-------------|----------------|----------------|
| m1.sh  | Row-count modulo changed from 4 to 2 (accepts 2- or 6-row inputs without error) | **SURVIVED** | **KILLED** |
| m2.sh  | Row-count check removed entirely | KILLED | KILLED |
| m3.sh  | Column-count modulo changed from 3 to 2 | KILLED | KILLED |
| m4.sh  | Column-count check removed entirely | KILLED | KILLED |
| m5.sh  | Row error message says "columns" instead of "lines" | KILLED | KILLED |
| m6.sh  | Row-count condition inverted (`== 0` instead of `!= 0`) | KILLED | KILLED |
| m7.sh  | Column check compares `lines[1]` length instead of `lines[0]` | SURVIVED | SURVIVED* |
| m8.sh  | Row-count check uses `% 4 == 3` (only catches 3-line inputs) | **SURVIVED** | **KILLED** |

*m7 targets a different gap (non-uniform line widths) not addressed by this task.

## Uncovered Behaviour Identified

The 18 existing tests only test a **3-line** input as the "wrong row count" error case.
Any input with **2 lines** (also not a multiple of 4) is never exercised.

This allows:
- **m1.sh** to survive: its `% 2` check still catches 3-line input (3 % 2 = 1 ≠ 0), but would silently accept 2-line input (2 % 2 = 0).
- **m8.sh** to survive: its `% 4 == 3` check catches 3-line input but accepts 2-line input (2 % 4 = 2 ≠ 3).

## New Test Added

```bash
test_input_with_two_lines_raises_an_error() { # @test
    [[ $BATS_RUN_SKIPPED == "true" ]] || skip
    run bash ocr_numbers.sh << INPUT
   
   
INPUT
    assert_failure
    assert_output "Number of input lines is not a multiple of four"
}
```

- Input: 2 lines, each 3 spaces wide (column count = 3, so column check passes).
- Expected: failure with the standard row-count error message.
- This test **kills m1 and m8** (the surviving row-count mutants).

## Results

- **19 tests** after regeneration (up from 18)
- All 19 pass with the real `.meta/example.sh`
- `bin/validate_one_exercise exercises/practice/ocr-numbers` → 19/19 pass
- `bin/configlet lint` → passes
- New test kills m1 (SURVIVED → KILLED) and m8 (SURVIVED → KILLED)
