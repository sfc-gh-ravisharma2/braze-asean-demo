# Snowflake Intelligence Agent Setup

## Manual Configuration (Must be done in Snowsight UI)

### Steps

1. Navigate to **AI & ML > Snowflake Intelligence** in Snowsight
2. Click **+ New Agent**
3. Configure:
   - **Name**: ASEAN Marketing Intelligence Agent
   - **Description**: AI assistant that helps marketing teams analyze customer segments, churn risk, campaign performance, and product reviews for the ASEAN luxury retail brand.

4. **Add Tool 1 — Cortex Analyst**:
   - Semantic View: `BRAZE_ASEAN_DEMO.ANALYTICS.MARKETING_INTELLIGENCE_VIEW`

5. **Add Tool 2 — Cortex Search**:
   - Search Service: `BRAZE_ASEAN_DEMO.ANALYTICS.REVIEW_SEARCH`
   - Max results: 5
   - ID column: REVIEW_ID
   - Title column: REVIEW_TEXT
   - Filters: CATEGORY, RATING

6. Click **Save**

### Sample Questions to Ask

#### Cortex Analyst (structured data)
- "How many high-value customers are at risk of churning in Singapore?"
- "What's the average predicted LTV for Platinum customers?"
- "Which customer segment has the highest churn score?"
- "Show me the top 5 countries by total LTV at risk"
- "What percentage of customers are in the High-Value-At-Risk segment?"
- "Compare average churn scores across loyalty tiers"

#### Cortex Search (unstructured reviews)
- "What are customers saying about Secretlab chairs?"
- "Find negative reviews about delivery or shipping"
- "Show me reviews about watches and luxury experience"
- "What feedback do customers have about the mobile app?"

### Demo Tip
During the live demo, ask:
> "Which high-value customers in Singapore are at risk of churning, and what's the total LTV at stake?"

This showcases that a marketer can ask a business question in plain English and get an actionable answer — no SQL, no data team dependency.
