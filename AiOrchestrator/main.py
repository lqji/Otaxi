import os
import uvicorn
from fastapi import FastAPI, BackgroundTasks
from pydantic import BaseModel
from supabase import create_client, Client
import autogen
from typing import List, Dict, Any
from dotenv import load_dotenv

load_dotenv()

app = FastAPI(title="Agentic AI Orchestration Layer")

SUPABASE_URL = os.environ.get("SUPABASE_URL", "https://mock.supabase.co")
SUPABASE_KEY = os.environ.get("SUPABASE_SERVICE_ROLE_KEY", "mock_key")
supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)

# AutoGen Config
llm_config = {
    "config_list": [
        {
            "model": "gpt-4",
            "api_key": os.environ.get("OPENAI_API_KEY", "mock_api_key")
        }
    ],
    "cache_seed": 43
}

# --- TOOLS ---
def fetch_pending_tasks() -> List[Dict[str, Any]]:
    """Fetches all tasks with status 'pending'."""
    print("[TOOL EXECUTION] Fetching pending tasks...")
    # Mocking DB call for safety during demo
    return [{"id": "DEL-101", "pickup": "Warehouse A", "dropoff": "Customer X", "weight_kg": 5}]

def find_nearest_driver(lat: float, lng: float) -> str:
    """Finds the online driver closest to the given coordinates."""
    print(f"[TOOL EXECUTION] Finding nearest driver to {lat}, {lng}...")
    return "DRIVER-42"

def assign_task(task_id: str, driver_id: str) -> str:
    """Assigns a task to a driver in the Supabase database."""
    print(f"[TOOL EXECUTION] Assigning Task {task_id} to Driver {driver_id}...")
    # Mocking DB update
    return f"Success: {task_id} assigned to {driver_id}."

# --- AGENTS ---
router_agent = autogen.AssistantAgent(
    name="RoutingAgent",
    system_message="You are the Routing Agent. You cluster pending orders and determine coordinates.",
    llm_config=llm_config,
)

dispatch_agent = autogen.AssistantAgent(
    name="DispatchAgent",
    system_message="You are the Dispatch Agent. Use your tools to fetch pending tasks, find nearest drivers, and assign them. You MUST use the tools provided.",
    llm_config=llm_config,
)

user_proxy = autogen.UserProxyAgent(
    name="Admin",
    human_input_mode="NEVER",
    max_consecutive_auto_reply=2,
    is_termination_msg=lambda x: x.get("content", "") and x.get("content", "").rstrip().endswith("TERMINATE"),
    code_execution_config={"work_dir": "workspace"},
)

# Register Tools
autogen.agentchat.register_function(
    fetch_pending_tasks,
    caller=dispatch_agent,
    executor=user_proxy,
    name="fetch_pending_tasks",
    description="Gets all unassigned tasks."
)

autogen.agentchat.register_function(
    find_nearest_driver,
    caller=dispatch_agent,
    executor=user_proxy,
    name="find_nearest_driver",
    description="Gets the ID of the closest available driver given lat/lng."
)

autogen.agentchat.register_function(
    assign_task,
    caller=dispatch_agent,
    executor=user_proxy,
    name="assign_task",
    description="Updates the database to assign a task to a driver."
)

class WebhookPayload(BaseModel):
    record: dict
    type: str

@app.post("/webhook/task_created")
async def handle_new_task(payload: WebhookPayload):
    task = payload.record
    message = f"New delivery task {task.get('id')} requires dispatch. Start processing. End with TERMINATE when done."
    
    chat_result = user_proxy.initiate_chat(
        dispatch_agent,
        message=message,
        summary_method="reflection_with_llm"
    )
    
    return {"status": "Swarm dispatched"}

if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
