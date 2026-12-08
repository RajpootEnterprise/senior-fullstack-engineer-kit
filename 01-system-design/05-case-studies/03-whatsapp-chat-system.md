# Case Study: Design WhatsApp / Real-Time Chat System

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
A real-time chat system (WhatsApp, Slack, Discord) requires **persistent bidirectional connections** (WebSockets), **low-latency message delivery**, **offline message queuing**, **read receipts**, and **end-to-end encryption (E2EE)**.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [02. Twitter / News Feed](./02-twitter-news-feed.md).
- **Next:** [04. YouTube / Netflix Video Streaming](./04-youtube-netflix-video-streaming.md).

## 3. Core Concepts Explained from Zero
- **WebSockets:** Full-duplex TCP connection between client and **Chat Gateway** (unlike HTTP polling).
- **Presence Service:** Tracks `online` / `last_seen` via periodic heartbeats in Redis with a short TTL (e.g., 30s).
- **Message Ordering:** Use per-conversation **Snowflake IDs** or sequence numbers.

## 4. Deep Dive: Internals & Under the Hood
1. Alice sends a message over her WebSocket to `Chat Server 1`.
2. `Chat Server 1` persists the message to **Cassandra/ScyllaDB** (partitioned by `channel_id`, clustered by `message_id`).
3. `Chat Server 1` checks Redis (`session:<bob_id>`) to find which Chat Server Bob is connected to (`Chat Server 2`), and forwards via Kafka/gRPC.
4. If Bob is offline, trigger **Push Notification** (APNs/FCM) and deliver when Bob reconnects.

## 5. Code Examples
```java
// Spring WebSocket STOMP Message Handler
@Controller
public class ChatController {
    private final SimpMessagingTemplate messaging;
    public ChatController(SimpMessagingTemplate messaging) { this.messaging = messaging; }

    @MessageMapping("/chat.send")
    public void sendMessage(ChatMessage msg) {
        messaging.convertAndSend("/topic/channel." + msg.channelId(), msg);
    }
}
```

## 6. Architecture & Flow Diagrams
```mermaid
sequenceDiagram
    participant A as Alice
    participant CS1 as Chat Server 1
    participant DB as ScyllaDB/Cassandra
    participant CS2 as Chat Server 2
    participant B as Bob

    A->>CS1: WebSocket Send(msg)
    CS1->>DB: Persist(channel_id, msg_id)
    CS1->>CS2: Route to Bob's server
    CS2-->>B: WebSocket Deliver(msg)
    B-->>CS2: ACK (Delivered/Read)
```

## 7. Real-World Usage
- **WhatsApp:** Uses Erlang/BEAM for millions of concurrent WebSocket connections per server + Signal Protocol for E2EE.
- **Discord:** Uses Elixir + ScyllaDB partitioned by `(channel_id, bucket)`.

## 8. Market Standard & Best Practices
1. Never store media (images/videos) in the chat DB—upload to **S3** and send the URL/key in the message.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- **Heartbeat Storms:** Stagger heartbeat intervals with jitter so millions of clients don't ping Presence at the exact same second.

## 10. Performance, Security, and Scalability Considerations
- **E2EE:** Keys live only on user devices; servers only route encrypted ciphertext.

## 11. Comparison with Alternatives
| Protocol | Direction | Overhead | Best For |
| :--- | :--- | :--- | :--- |
| **HTTP Long Polling** | Server $\rightarrow$ Client | High | Legacy fallback |
| **SSE** | Server $\rightarrow$ Client | Low | Live feeds, LLM streaming |
| **WebSockets** | Full-duplex | Very Low | Chat, multiplayer |

## 12. What's New & Upcoming
- **WebTransport (HTTP/3):** Emerging low-latency alternative to WebSockets without head-of-line blocking.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Why WebSockets over HTTP?* — Persistent full-duplex connection, no repeated HTTP header/handshake overhead.
2. **Intermediate:** *How do you handle group chats with 500 members?* — Fan-out message to online members' chat servers; push notifications for offline members.
3. **Advanced:** *How do you store trillions of messages?* — Wide-column store (Cassandra/ScyllaDB) partitioned by `(channel_id, time_bucket)` with `message_id` clustering key.

## 14. Hands-On Exercises & Mini Projects
1. Build a 2-user WebSocket chat in Spring Boot + STOMP.

## 15. Cheat Sheet
- **WebSockets** + **Redis Session Map** + **Cassandra/ScyllaDB** + **S3 for media** + **APNs/FCM**.

## 16. References
- Discord Engineering — *How Discord Stores Trillions of Messages*
