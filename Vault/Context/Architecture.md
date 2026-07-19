---
created: 2026-06-17
type: context
tags:
  - context
  - architecture
---

# Architecture

> High-level shape of the system. Keep this short — it's read every session.
> Update it whenever the architecture changes; record big choices as ADRs in
> `[[0001-context-as-source-of-truth|Decisions]]`.

## Overview
<!-- 3-5 sentences: what the system does and its major pieces. -->

## Pattern
<!-- e.g. clean / hexagonal / layered / modular-monolith / microservices -->

## Components
<!-- bullet each major component and its responsibility -->
- 

## Data flow
<!-- request → ... → response; or event flow -->

## External dependencies
<!-- databases, queues, third-party APIs -->
- 

## Diagram
```mermaid
flowchart LR
  client --> api
  api --> db[(database)]
```
