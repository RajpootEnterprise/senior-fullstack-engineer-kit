# Case Study: Design YouTube / Netflix Video Streaming

## Table of Contents
1. [Overview](#1-overview)
2. [Prerequisites & Learning Path](#2-prerequisites--learning-path)
3. [Core Concepts Explained from Zero](#3-core-concepts-explained-from-zero)
4. [Deep Dive: Internals & Under the Hood](#4-deep-dive-internals--under-the-hood)
5. [Code Examples](#5-code-examples)
6. [Architecture & Flow Diagrams](#6-architecture--flow-diagrams)
7. [Real-World Usage](#7-real-world-usage)
8. [Market Standard & Best Practices](#8-market-standard--best-practices)
9. [Anti-Patterns, Common Mistakes & Troubleshooting](#9-anti-patterns-common-mistakes--troubleshooting)
10. [Performance, Security, and Scalability Considerations](#10-performance-security-and-scalability-considerations)
11. [Comparison with Alternatives](#11-comparison-with-alternatives)
12. [What's New & Upcoming](#12-whats-new--upcoming)
13. [Interview Questions (Beginner to Advanced)](#13-interview-questions-beginner-to-advanced)
14. [Hands-On Exercises & Mini Projects](#14-hands-on-exercises--mini-projects)
15. [Cheat Sheet](#15-cheat-sheet)
16. [References](#16-references)

---

## 1. Overview
Video streaming platforms handle **massive upload bandwidth** and **even larger playback bandwidth** across varying network speeds—requiring **DAG-based transcoding pipelines**, **Adaptive Bitrate Streaming (HLS/DASH)**, and **global CDNs**.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [03. WhatsApp Chat System](./03-whatsapp-chat-system.md).
- **Next:** [05. Uber Ride Matching](./05-uber-ride-matching.md).

## 3. Core Concepts Explained from Zero
- **Transcoding:** Converting raw video into multiple resolutions (`360p`, `720p`, `1080p`, `4K`) and codecs (`H.264`, `VP9`, `AV1`).
- **Adaptive Bitrate Streaming (HLS / MPEG-DASH):** Splits video into small **2–10 second chunks** (`.ts` / `.m4s`) listed in a manifest (`.m3u8` / `.mpd`). The player dynamically switches quality per chunk based on bandwidth.

## 4. Deep Dive: Internals & Under the Hood
- **Upload:** Client uploads raw video directly to **S3** via **multipart pre-signed URLs**.
- **Transcoding DAG:** S3 event triggers a queue $\rightarrow$ **Split into GOPs (Group of Pictures)** $\rightarrow$ parallel workers transcode chunks $\rightarrow$ merge & push to **CDN**.

## 5. Code Examples
```text
# Example HLS Master Playlist (master.m3u8)
#EXTM3U
#EXT-X-STREAM-INF:BANDWIDTH=800000,RESOLUTION=640x360
360p/index.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=2800000,RESOLUTION=1280x720
720p/index.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=5000000,RESOLUTION=1920x1080
1080p/index.m3u8
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    U[Creator] -->|Multipart Upload| S3[(Raw S3)]
    S3 -->|Event| Q[Transcoding Queue]
    Q --> W[Parallel FFmpeg Workers]
    W --> Out[(Encoded Chunks S3)]
    Out --> CDN[Global CDN]
    CDN -->|HLS/DASH| Viewer[Viewer]
```

## 7. Real-World Usage
- **Netflix:** Uses **Open Connect** CDN appliances inside ISPs; pre-positions popular shows overnight.

## 8. Market Standard & Best Practices
1. Always chunk uploads (multipart) so a dropped Wi-Fi connection resumes instead of restarting.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Streaming a single monolithic `.mp4` file instead of HLS/DASH chunks—causes buffering on mobile networks.

## 10. Performance, Security, and Scalability Considerations
- Use **DRM** (Widevine, FairPlay) + signed CDN cookies for paid content.

## 11. Comparison with Alternatives
| Protocol | Compatibility | Latency |
| :--- | :--- | :--- |
| **HLS** | Universal (Apple + Web) | 4–15s (Low-Latency HLS: ~2s) |
| **MPEG-DASH** | Web / Android | 4–15s |
| **WebRTC** | Real-time calls | `< 500 ms` |

## 12. What's New & Upcoming
- **AV1 Codec:** 30% better compression than H.264/VP9, reducing CDN bandwidth bills significantly.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *How does Adaptive Bitrate Streaming work?* — Video is split into short chunks at multiple bitrates; the player picks the best quality for current bandwidth.
2. **Intermediate:** *How do you speed up transcoding a 2-hour 4K movie?* — Split into GOPs and transcode chunks in parallel across workers.
3. **Advanced:** *How does Netflix minimize ISP transit costs?* — By placing Open Connect CDN servers directly inside local ISP datacenters.

## 14. Hands-On Exercises & Mini Projects
1. Use `ffmpeg` to convert an `.mp4` into an HLS `.m3u8` playlist.

## 15. Cheat Sheet
- **Multipart S3 Upload** $\rightarrow$ **Parallel GOP Transcoding** $\rightarrow$ **HLS/DASH** $\rightarrow$ **CDN**.

## 16. References
- Netflix TechBlog — *Open Connect*
