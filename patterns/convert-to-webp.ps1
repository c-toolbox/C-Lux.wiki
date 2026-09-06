mkdir -Force webp | Out-Null
gci *.mp4 | %{ ffmpeg -hide_banner -loglevel warning -y -i $_.FullName -vf "fps=15,scale=640:-2:flags=lanczos" -c:v libwebp -lossless 0 -q:v 75 -compression_level 6 -loop 0 -an -fps_mode passthrough "webp\$($_.BaseName).webp" }
