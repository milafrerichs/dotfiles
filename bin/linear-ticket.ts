#!/usr/bin/env bun

import { LinearClient } from "@linear/sdk";

interface TicketInfo {
  id: string;
  identifier: string;
  title: string;
  description: string;
  branchName: string;
  url: string;
}

async function getTicketInfo(ticketIdentifier: string): Promise<TicketInfo | null> {
  const apiKey = process.env.LINEAR_API_KEY;

  if (!apiKey) {
    console.error("Error: LINEAR_API_KEY environment variable is not set");
    process.exit(1);
  }

  const client = new LinearClient({ apiKey });

  try {
    // Search for the issue by identifier (e.g., "EQM-123")
    const issue = await client.issue(ticketIdentifier);

    if (!issue) {
      console.error(`Error: Could not find ticket ${ticketIdentifier}`);
      return null;
    }

    const ticketInfo: TicketInfo = {
      id: issue.id,
      identifier: issue.identifier,
      title: issue.title,
      description: issue.description || "",
      branchName: issue.branchName,
      url: issue.url,
    };

    return ticketInfo;
  } catch (error) {
    console.error(`Error fetching ticket: ${error}`);
    return null;
  }
}

async function main() {
  const args = process.argv.slice(2);

  if (args.length === 0) {
    console.error("Usage: linear-ticket.ts <ticket-identifier> [field]");
    console.error("Fields: id, identifier, title, description, branchName, url, json");
    process.exit(1);
  }

  const ticketIdentifier = args[0];
  const field = args[1] || "json";

  const ticketInfo = await getTicketInfo(ticketIdentifier);

  if (!ticketInfo) {
    process.exit(1);
  }

  if (field === "json") {
    console.log(JSON.stringify(ticketInfo, null, 2));
  } else if (field in ticketInfo) {
    console.log(ticketInfo[field as keyof TicketInfo]);
  } else {
    console.error(`Unknown field: ${field}`);
    console.error("Available fields: id, identifier, title, description, branchName, url, json");
    process.exit(1);
  }
}

main();
