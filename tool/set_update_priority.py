"""Marks a Minnu Puzzles release on Google Play with an in-app update priority (0-5).

Priority 4 or 5 makes the app show Play's full-screen "Update now" screen until
the update installs (see flutter_app/lib/services/updates.dart). 0 to 3 never
interrupt play. Play Console's screens can't set this; only the publishing API can.

One-time setup (yours):
  1. Google Cloud: create a service account and download its JSON key. Keep it out of the repo.
  2. Play Console > Users and permissions > Invite new users: add the service account's
     email with "Release apps to testing tracks" (and production later) for Minnu Puzzles.
  3. pip install google-api-python-client google-auth

Use, after the release with that version code is uploaded to the track:
  python3 tool/set_update_priority.py --key ~/keys/play-service-account.json \
      --track alpha --version-code 2 --priority 5

The closed test track created in the Console is usually called "alpha"; the script
lists the track names if the one you give doesn't exist.
"""
import argparse
import sys

from google.oauth2 import service_account
from googleapiclient.discovery import build

PACKAGE = 'com.dineshwaran.minnupuzzles'


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--key', required=True, help='service account JSON key file')
    ap.add_argument('--track', required=True, help='alpha (closed test), beta, internal or production')
    ap.add_argument('--version-code', type=int, required=True)
    ap.add_argument('--priority', type=int, required=True, choices=range(0, 6))
    a = ap.parse_args()

    creds = service_account.Credentials.from_service_account_file(
        a.key, scopes=['https://www.googleapis.com/auth/androidpublisher'])
    edits = build('androidpublisher', 'v3', credentials=creds, cache_discovery=False).edits()
    edit_id = edits.insert(packageName=PACKAGE, body={}).execute()['id']
    tracks = {t['track']: t for t in edits.tracks().list(packageName=PACKAGE, editId=edit_id).execute().get('tracks', [])}
    if a.track not in tracks:
        sys.exit(f"No track '{a.track}'. Tracks: {', '.join(tracks) or 'none'}")
    track = tracks[a.track]
    found = False
    for rel in track.get('releases', []):
        if str(a.version_code) in rel.get('versionCodes', []):
            rel['inAppUpdatePriority'] = a.priority
            found = True
    if not found:
        sys.exit(f'Version code {a.version_code} is not in a release on {a.track}. Upload it first.')
    edits.tracks().update(packageName=PACKAGE, editId=edit_id, track=a.track, body=track).execute()
    edits.commit(packageName=PACKAGE, editId=edit_id).execute()
    print(f'Set priority {a.priority} on version {a.version_code} in {a.track}.')


if __name__ == '__main__':
    main()
