"""Boundary adapter for Komal's C++ rule-based diagnostic engine.

Not yet implemented. Will invoke the compiled engine binary or shared library
using the JSON contract agreed upon in ``docs/architecture.md``.
"""


class DiagnosticEngineBridge:
    """Placeholder interface to the C++ diagnostic engine."""

    def __init__(self, binary_path: str = "") -> None:
        self.binary_path = binary_path

    def evaluate(self, symptoms: list[str]) -> dict[str, object]:
        raise NotImplementedError(
            "Diagnostic engine integration is not implemented yet."
        )
