# Tournament rules

Status: draft. The results and scoring sections describe existing data models.

## Results

[GameResult](../lib/core/models/game.dart) distinguishes wins, draws and
forfeits. A missing result is `null`. A double forfeit counts as a loss for
both players. A bye has its own type.

## Scoring

Each tournament carries [scoring settings](../lib/core/models/scoring.dart).
The defaults award one point for a win or a pairing-allocated bye, half a
point for a draw and zero for a loss.

## Pairing

`<fill text here>`

## Tiebreaks

`<fill text here>`
