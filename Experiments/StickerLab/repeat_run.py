"""Run the current word-limit retry experiment three times and collect the raw results."""

import json
import os
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path


BATCH_COUNT = 3
RUNS_PER_SCENARIO = 3
ATTEMPTS_PER_BATCH = 45
COMMAND = ["xcrun", "swift", "run", "-c", "release", "stickerlab", str(RUNS_PER_SCENARIO)]
SETTINGS = {
    "STICKERLAB_WIDE_LIMITS": "1",
    "STICKERLAB_ANON": "1",
    "STICKERLAB_WORD_LIMITS_ONLY": "1",
}


def run_batch(lab: Path, env: dict[str, str]) -> Path:
    result_dir = None
    with subprocess.Popen(
        COMMAND, cwd=lab, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        encoding="utf-8", errors="replace",
    ) as process:
        try:
            for line in process.stdout:
                print(line, end="", flush=True)
                if line.startswith("wrote "):
                    result_dir = (lab / line.removeprefix("wrote ").rstrip("\r\n")).resolve()
        except KeyboardInterrupt:
            if process.poll() is None:
                process.terminate()
            raise
        return_code = process.wait()

    if return_code:
        raise RuntimeError(f"StickerLab exited with status {return_code}.")
    if result_dir is None or result_dir.parent != (lab / "Results").resolve():
        raise RuntimeError("StickerLab did not report a run directory under Results.")
    return result_dir


def write_json(path: Path, data: dict) -> None:
    temporary = path.with_suffix(".tmp")
    temporary.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    temporary.replace(path)


def main(lab: Path) -> int:
    lab = lab.resolve()
    env = os.environ | SETTINGS
    env.pop("STICKERLAB_ORDER", None)

    stamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H-%M-%S-%fZ")
    output_dir = lab / "Results" / f"repeated-{stamp}"
    output_dir.mkdir(parents=True)
    output = output_dir / "all-results.json"
    batches = []
    aggregate = {
        "status": "running",
        "command": COMMAND,
        "environment": {**SETTINGS, "STICKERLAB_ORDER": None},
        "expectedBatches": BATCH_COUNT,
        "runsPerScenario": RUNS_PER_SCENARIO,
        "batches": batches,
    }
    write_json(output, aggregate)
    print(f"Combined JSON: {output}", flush=True)

    seen = set()
    exit_code = 0
    try:
        for index in range(1, BATCH_COUNT + 1):
            print(f"\nRunning batch {index}/{BATCH_COUNT}\n", flush=True)
            run_dir = run_batch(lab, env)
            if run_dir in seen:
                raise RuntimeError(f"StickerLab reused the run directory {run_dir}.")
            seen.add(run_dir)

            results = json.loads((run_dir / "results.json").read_text(encoding="utf-8"))
            if not isinstance(results, list) or len(results) != ATTEMPTS_PER_BATCH:
                raise RuntimeError(f"Expected {ATTEMPTS_PER_BATCH} attempts in {run_dir / 'results.json'}.")

            batches.append({
                "batch": index,
                "runDirectory": str(run_dir.relative_to(lab)),
                "report": str((run_dir / "report.md").relative_to(lab)),
                "catalog": json.loads((run_dir / "catalog.json").read_text(encoding="utf-8")),
                "results": results,
            })
            write_json(output, aggregate)
        aggregate["status"] = "completed"
    except KeyboardInterrupt:
        aggregate["status"] = "interrupted"
        exit_code = 130
    except (OSError, ValueError, RuntimeError) as error:
        aggregate.update(status="failed", error=str(error))
        print(str(error), file=sys.stderr, flush=True)
        exit_code = 1
    finally:
        write_json(output, aggregate)
        print(f"\nSaved {len(batches)}/{BATCH_COUNT} batches to {output}", flush=True)
    return exit_code


if __name__ == "__main__":
    sys.exit(main(Path(__file__).resolve().parent))
