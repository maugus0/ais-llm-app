from pydantic import BaseModel, Field, model_validator


class SummaryResponse(BaseModel):
    """Text summarization result with key points."""

    summary: str = Field(
        ...,
        description="Concise summary of the text",
        json_schema_extra={"example": "This article discusses the impact of AI on healthcare..."},
    )
    keyPoints: list[str] = Field(
        default_factory=list,
        description="Key points extracted from the text",
        json_schema_extra={"example": ["AI improves diagnosis", "Reduces costs", "Enhances patient care"]},
    )
    wordCount: int = Field(
        0,
        description="Word count of the summary",
        json_schema_extra={"example": 50},
    )

    @model_validator(mode="after")
    def set_word_count_from_summary(self) -> "SummaryResponse":
        """If wordCount was not provided by the LLM, derive it from the summary."""
        if self.wordCount <= 0 and self.summary:
            object.__setattr__(self, "wordCount", len(self.summary.split()))
        return self
