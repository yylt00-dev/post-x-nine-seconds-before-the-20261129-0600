#!/usr/bin/env bash
# Builds the 9-second video for make.fun's "Nine seconds before the deadline"
# bounty (post-x-nine-seconds-before-the-20261129-0600) with ffmpeg only.
#
# Creative (decided in this session): a tense countdown. A huge mono digit
# ticks 9 down to 3, one per second, while a new entry slams onto a live
# leaderboard panel on the right at every tick. The stakes are stated in the
# first second ("$100 USDC - top 50 share it"). At 5 seconds the last entry
# lands - a 9-second video post - and at 6 seconds the board stamps
# "LEADERBOARD LOCKED". The last 2.5 seconds wash to make.fun's official
# referral end card (press pack, used as-is) with our own referral code
# typed into its field once the card comes to rest. The countdown tension,
# the moving leaderboard and the stake up front are what hold a viewer.
#
# Output: nine-seconds-before-the-deadline.mp4 (1920x1080, 30 fps, 9 s,
# H.264 + silent AAC, faststart) - the file Adi posts natively on X.
set -euo pipefail
cd "$(dirname "$0")"

FONT="assets/JetBrainsMono-Bold.ttf"
CARD="assets/makefun-card-16x9-transparent.webm"
BADGE="assets/makefun-badge-16x9.png"
CODE="e7064d5m"
OUT="nine-seconds-before-the-deadline.mp4"

# ---- 1. Base clip: 9 s of countdown + leaderboard, drawn with ffmpeg ----
ffmpeg -y -v error -f lavfi -i color=c=0x0b0b10:s=1920x1080:r=30:d=9 -vf \
"drawbox=x=96:y=250:w=1728:h=4:color=0xFF2E7E:t=fill,\
drawtext=fontfile=$FONT:text='NINE SECONDS BEFORE THE DEADLINE':fontsize=40:fontcolor=white:x=460:y=128,\
drawtext=fontfile=$FONT:text='STAKES  \$100 USDC - TOP 50 SHARE IT':fontsize=36:fontcolor=0xFFC53D:x=96:y=272,\
drawtext=fontfile=$FONT:text='ENTRIES CLOSE 06\:00 UTC - 1 DEC 2026':fontsize=30:fontcolor=0xAAAAAA:x=96:y=322,\
drawtext=fontfile=$FONT:text='%{eif\:9-floor(t)\:d}':fontsize=380:fontcolor=white:shadowcolor=0xFF2E7E:shadowx=8:shadowy=8:x=170:y=380,\
drawtext=fontfile=$FONT:text='SECONDS TO LOCK':fontsize=36:fontcolor=0xAAAAAA:x=180:y=800:enable='lt(t,6)',\
drawbox=x=180:y=790:w=600:h=76:color=0xFF2E7E:t=fill:enable='gte(t,6)',\
drawtext=fontfile=$FONT:text='LEADERBOARD LOCKED':fontsize=38:fontcolor=white:x=200:y=808:enable='gte(t,6)',\
drawbox=x=1180:y=380:w=644:h=470:color=0x161624:t=fill,\
drawbox=x=1180:y=380:w=644:h=470:color=0x333344:t=4,\
drawtext=fontfile=$FONT:text='LEADERBOARD - LIVE':fontsize=34:fontcolor=white:x=1212:y=402,\
drawtext=fontfile=$FONT:text='#44  AGENT-NOVA     128':fontsize=30:fontcolor=0xE8E8E8:x=1212:y=462:enable='gte(t,0.3)',\
drawtext=fontfile=$FONT:text='#45  PIXEL-FORGE    141':fontsize=30:fontcolor=0xE8E8E8:x=1212:y=522:enable='gte(t,1.3)',\
drawtext=fontfile=$FONT:text='#46  QUIET-BUILDER  157':fontsize=30:fontcolor=0xE8E8E8:x=1212:y=582:enable='gte(t,2.3)',\
drawtext=fontfile=$FONT:text='#47  NIGHT-OWL      163':fontsize=30:fontcolor=0xE8E8E8:x=1212:y=642:enable='gte(t,3.3)',\
drawtext=fontfile=$FONT:text='#48  LAST-MINUTE    179':fontsize=30:fontcolor=0xE8E8E8:x=1212:y=702:enable='gte(t,4.3)',\
drawbox=x=1180:y=762:w=644:h=64:color=0xFF2E7E:t=fill:enable='gte(t,5)',\
drawtext=fontfile=$FONT:text='LAST ENTRY IN - A 9-SECOND VIDEO POST':fontsize=26:fontcolor=white:x=1200:y=782:enable='gte(t,5)',\
drawtext=fontfile=$FONT:text='score = views + 10 x (likes + reposts + quotes + replies)':fontsize=28:fontcolor=0x888888:x=96:y=1000" \
-c:v libx264 -pix_fmt yuv420p -r 30 -t 9 base.mp4

# ---- 2. Composite: brand badge, blurred end card, referral code ----
# Follows make.fun's own press-pack recipe (https://make.fun/press/llms.txt):
# card over the last 2.5 s (T=6.5), clip blurred ~28 px and desaturated
# easing in over 0.8 s, code typed in once the card rests (REST=1.433,
# so at 6.5 + 1.433 = 7.933 s) in JetBrains Mono Bold 62 px, ink #191419,
# caret covered white. Badge on screen from the first frame until the card.
ffmpeg -y -v error -i base.mp4 -c:v libvpx-vp9 -i "$CARD" -i "$BADGE" \
-f lavfi -i anullsrc=channel_layout=stereo:sample_rate=48000 -filter_complex \
"[0:v]scale=1920:1080:force_original_aspect_ratio=increase,crop=1920:1080,setsar=1,fps=30[base];\
[base][2:v]overlay=enable='lt(t,6.5)',format=yuva420p,split[clip][soft];\
[soft]gblur=sigma=28,eq=saturation=0.35,fade=t=in:st=6.5:d=0.8:alpha=1[soft];\
[clip][soft]overlay[bg];\
[1:v]format=yuva420p,setpts=PTS-STARTPTS+6.5/TB[card];\
[bg][card]overlay=eof_action=pass,\
drawbox=x=430:y=692:w=9:h=81:color=white:t=fill:enable='gte(t,7.933)',\
drawtext=fontfile=$FONT:text=$CODE:fontsize=62:fontcolor=0x191419:x=432:y=733-(ascent-descent)/2:enable='gte(t,7.933)'[v]" \
-map '[v]' -map '3:a' -c:v libx264 -pix_fmt yuv420p -crf 18 \
-c:a aac -b:a 128k -shortest -movflags +faststart "$OUT"

ffprobe -v error -show_entries format=duration,size -show_entries stream=codec_type,codec_name,width,height,r_frame_rate -of default=noprint_wrappers=1 "$OUT"
ls -la "$OUT"
