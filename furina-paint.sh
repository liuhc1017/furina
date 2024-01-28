#!/usr/bin/env bash

set -euo pipefail

# Paint the Furina contribution art during the 2024 calendar year.
# The 52 columns align with GitHub weeks beginning Sunday 2024-01-14.
# Every non-zero cell falls between 2024-01-01 and 2024-12-31.

MESSAGES=(
  "永世传颂，神爱众人，不休独舞，芙门永存！"
  "头悬剑，翩起舞，罪人舞步旋"
  "神座崩，终成人，宣布无人罪！"
  "昔有水国，其名枫丹。"
  "天理垂预言于穹顶"
  "洪涛覆世之劫悬于众生头顶"
  "于是神立于高座。其名芙宁娜。"
  "世人见其华服冠冕"
  "然世人所见，不过戏幕一角。"
  "神知预言不可违"
  "可神仍立于台前。"
  "一日如此。十年如此。百年如此。"
  "五百年亦如此。"
  "故世人观戏，而神困于戏。"
  "世人可离席，神不可。"
  "世人可遗忘，神不可。"
  "世人可哭泣，神不可。"
  "于是神以笑容为冠，以孤独为袍"
  "以谎言为锁，以岁月为刑。"
  "五百年风雨，五百年独行。"
  "无人可知，无人可诉，无人可信。"
  "故其舞非为荣耀而舞。"
  "乃为枫丹众生而舞。"
  "为稚子之欢笑而舞。"
  "为恋人之相守而舞。"
  "为老人之余生而舞。"
  "为未曾相识之千万生灵而舞。"
  "故其独舞五百载，而未尝停步。"
  "海潮升腾，神谕兑现。"
  "神座之上，再无神明。"
  "权柄归海，神格崩解。"
  "非神也。乃人也。"
  "芙宁娜之伟大，不在其为神。"
  "凡人背负神职而守护众生，此乃奇迹。"
  "其无权柄，却担天下之重。"
  "其无神力，却守万民之安。"
  "其无神格，却有神心。"
  "水国有神，其名芙宁娜。"
  "其身为人，其志近神。"
  "宁受百世孤苦，不令众生沉沦。"
  "此谓大爱。此谓牺牲。此谓芙宁娜。"
)

# Rows are arranged in GitHub's rendered order: Sunday through Saturday.
# The source artwork was Monday through Sunday, so it is rotated here.
GRIDS=(
  "0044444004000400444400044400400040004440000000000000"
  "0040000004000400400040004000440040040004000404000000"
  "0040000004000400400040004000404040040004004444400000"
  "0044440004000400444400004000400440044444004444400000"
  "0040000004000400404000004000400040040004000444000000"
  "0040000004000400400400004000400040040004000040000000"
  "0040000000444000400040044400400040040004000000000000"
)

# There are 109 lit days. Using 10 commits on the first 32 and 9 on the
# remaining 77 produces exactly 1,013 commits without lighting blank cells.
# The seed/root commit belongs to the first lit day and is subtracted below.
SEED_DATE="2024-01-28"
MSG_IDX=0
TOTAL=0
ACTIVE_IDX=0

for ((week=0; week<52; week++)); do
  for day in 0 1 2 3 4 5 6; do
    ROW="${GRIDS[$day]}"
    INTENSITY="${ROW:$week:1}"
    OFFSET=$((week * 7 + day))
    TARGET=$(date -j -v+"${OFFSET}"d -f "%Y-%m-%d" "2024-01-14" "+%Y-%m-%d")

    if ((INTENSITY > 0)); then
      INTENSITY=9
      if ((ACTIVE_IDX < 32)); then
        INTENSITY=10
      fi
      ACTIVE_IDX=$((ACTIVE_IDX + 1))
    fi

    if [[ "$TARGET" == "$SEED_DATE" ]]; then
      INTENSITY=$((INTENSITY - 1))
    fi

    for ((c=0; c<INTENSITY; c++)); do
      MSG="${MESSAGES[$MSG_IDX % ${#MESSAGES[@]}]}"
      printf '<!-- contribution-art: %s %d -->\n' "$TARGET" "$c" >> README.md
      git add README.md
      GIT_AUTHOR_DATE="${TARGET}T12:00:00+08:00" \
      GIT_COMMITTER_DATE="${TARGET}T12:00:00+08:00" \
        git commit --quiet -m "$MSG"
      MSG_IDX=$((MSG_IDX + 1))
      TOTAL=$((TOTAL + 1))
    done
  done
done

echo "Done: $TOTAL generated commits plus the seed commit."
