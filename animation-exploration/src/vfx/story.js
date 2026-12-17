// Pour → Splash → Coin. Story time in seconds; tune the beats here.
//
// 0.00 - 1.00  Pour: colour streams fall from above and narrow to one point.
//              The crater opens under them just before they hit (anticipation).
// 1.00         Impact: flash, shake, the splash crown erupts and swirls.
// 1.30 - 2.02  The coin pops up out of the crater spinning, falls back, lands
//              with a squash.
// 2.02 - 3.60  Settled: crown around the coin, a glint, then it holds.
export const STORY = {
  impact: 1.0,
  coinPop: 1.3,
  coinRise: 0.42, // coin rising out of the crater
  coinFall: 0.3, // coin falling back in
};

export const COIN_LAND = STORY.coinPop + STORY.coinRise + STORY.coinFall;
