"""Transcribe an available lecture audio or video file to a timed SRT locally.

Install: python -m pip install faster-whisper==1.2.1 av==16.1.0
Example: python cseg437_transcribe.py lesson.mp4 Q8aMxQrekck.srt
"""

import argparse
from pathlib import Path
from tempfile import NamedTemporaryFile


def timestamp(seconds):
    milliseconds = max(0, round(seconds * 1000))
    whole_seconds, millis = divmod(milliseconds, 1000)
    minutes, seconds = divmod(whole_seconds, 60)
    hours, minutes = divmod(minutes, 60)
    return f"{hours:02d}:{minutes:02d}:{seconds:02d},{millis:03d}"


def save_srt(segments, output):
    output.parent.mkdir(parents=True, exist_ok=True)
    with NamedTemporaryFile(
        "w", encoding="utf-8", dir=output.parent, delete=False
    ) as target:
        temporary_path = Path(target.name)
        count = 0
        try:
            for segment in segments:
                caption = segment.text.strip()
                if not caption:
                    continue
                count += 1
                target.write(
                    f"{count}\n{timestamp(segment.start)} --> "
                    f"{timestamp(segment.end)}\n{caption}\n\n"
                )
        except BaseException:
            target.close()
            temporary_path.unlink(missing_ok=True)
            raise
    if not count:
        temporary_path.unlink()
        raise SystemExit("No speech was transcribed. The previous output, if any, was kept.")
    temporary_path.replace(output)
    return count


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("media", type=Path, help="Local lecture audio or video file")
    parser.add_argument("output", type=Path, help="Destination .srt file")
    parser.add_argument("--model", default="large-v3")
    parser.add_argument("--language", default="ko")
    parser.add_argument("--device", choices=("cpu", "cuda"), default="cpu")
    args = parser.parse_args()
    if not args.media.is_file():
        parser.error("the local media file does not exist")
    if args.output.suffix.lower() != ".srt" or args.media.resolve() == args.output.resolve():
        parser.error("provide a separate .srt output path")

    from faster_whisper import WhisperModel

    compute_type = "int8" if args.device == "cpu" else "float16"
    model = WhisperModel(args.model, device=args.device, compute_type=compute_type)
    segments, info = model.transcribe(
        str(args.media), language=args.language, beam_size=5, vad_filter=True
    )
    count = save_srt(segments, args.output)
    print(f"Wrote {count} caption cues ({info.language}) to {args.output}")


if __name__ == "__main__":
    main()
