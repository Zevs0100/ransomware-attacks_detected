import sys
import logging
from typing import Optional
import requests
import configparser
import os

CONFIG_PATH = "/etc/komrad/ksc_api.conf"
LOGIN_PATH = "/api/v1.0/login"
FIND_HOSTS_PATH = "/api/v1.0/ChunkAccessor.GetItemsChunk"
MOVE_HOSTS_PATH = "/api/v1.0/HostGroup.MoveHosts"
KSC_BASE_URL = None
KSC_USERNAME = None
KSC_PASSWORD = None
VERIFY_SSL = False
HTTP_TIMEOUT = 30
QUARANTINE_GROUP_ID = None

class KSCError(Exception):
    pass

def load_config(path: str = CONFIG_PATH) -> None:
    global KSC_BASE_URL, KSC_USERNAME, KSC_PASSWORD, VERIFY_SSL, QUARANTINE_GROUP_ID
    if not os.path.isfile(path):
        raise KSCError(f"Config file not found: {path}")
    cfg = configparser.ConfigParser()
    cfg.read(path)
    if "ksc" not in cfg:
        raise KSCError(f"Section [ksc] not found in config {path}")
    sec = cfg["ksc"]
    KSC_BASE_URL = sec.get("base_url")
    KSC_USERNAME = sec.get("username")
    KSC_PASSWORD = sec.get("password")
    VERIFY_SSL = sec.getboolean("verify_ssl", fallback=False)
    QUARANTINE_GROUP_ID = sec.getint("quarantine_group_id", fallback=None)
    if not KSC_BASE_URL or not KSC_USERNAME or not KSC_PASSWORD or QUARANTINE_GROUP_ID is None:
        raise KSCError("Missing required parameters in config file")

def ksc_request(session: requests.Session, path: str, payload: dict) -> dict:
    url = f"{KSC_BASE_URL}{path}"
    resp = session.post(url, json=payload, timeout=HTTP_TIMEOUT, verify=VERIFY_SSL)
    if not resp.ok:
        raise KSCError(f"HTTP {resp.status_code} {url}: {resp.text}")
    data = resp.json()
    if isinstance(data, dict) and data.get("Error"):
        raise KSCError(f"KSC method error: {data['Error']}")
    return data

def ksc_login(session: requests.Session) -> None:
    payload = {"userName": KSC_USERNAME, "password": KSC_PASSWORD}
    data = ksc_request(session, LOGIN_PATH, payload)
    sid = data.get("Sid") or data.get("sid") or data.get("strSession")
    if not sid:
        raise KSCError(f"No SID in login response: {data}")
    session.headers.update({"X-KSC-Sid": sid})

def ksc_find_host_id(session: requests.Session, hostname: str) -> Optional[int]:
    payload = {
        "wstrFilter": (
            f'KLHST_WKS_HOSTNAME = "{hostname}" or '
            f'KLHST_WKS_DN = "{hostname}" or '
            f'KLHST_WKS_FQDN = "{hostname}"'
        ),
        "wstrDomainName": "",
        "pFields2Return": [
            "KLHST_WKS_HOSTNAME",
            "KLHST_WKS_DN",
            "KLHST_WKS_FQDN",
        ],
    }
    data = ksc_request(session, FIND_HOSTS_PATH, payload)
    items = None
    if isinstance(data, dict):
        pxg = data.get("PxgRetVal") or data
        klcsp = pxg.get("KLCSP_ITERATOR") if isinstance(pxg, dict) else None
        items = (klcsp or pxg).get("Items") if isinstance(klcsp or pxg, dict) else None
    if not items:
        logging.warning("No hosts found in KSC for '%s'", hostname)
        return None
    first = items[0]
    host_id = first.get("id") or first.get("hostId") or first.get("DevId")
    if host_id is None:
        raise KSCError(f"Cannot extract host id from: {first}")
    return int(host_id)

def ksc_move_host_to_quarantine(session: requests.Session, host_id: int) -> None:
    logging.info("Moving host_id=%s to quarantine group_id=%s",
                 host_id, QUARANTINE_GROUP_ID)
    payload = {
        "nGroupId": QUARANTINE_GROUP_ID,
        "pHosts": [host_id],
    }
    data = ksc_request(session, MOVE_HOSTS_PATH, payload)
    logging.info("MoveHosts response: %s", data)

def main():
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <hostname>", file=sys.stderr)
        sys.exit(1)
    hostname = sys.argv[1]
    load_config()
    logging.info("Quarantine host '%s' via KSC", hostname)
    with requests.Session() as session:
        ksc_login(session)
        host_id = ksc_find_host_id(session, hostname)
        if host_id is None:
            logging.error("Host '%s' not found in KSC", hostname)
            sys.exit(2)
        ksc_move_host_to_quarantine(session, host_id)

if __name__ == "__main__":
    try:
        main()
    except KSCError as e:
        logging.error("KSCError: %s", e)
        sys.exit(10)
    except Exception as e:
        logging.exception("Unexpected error: %s", e)
        sys.exit(11)