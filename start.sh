#!/bin/bash
flutter build web --base-href / 2>&1
npx serve -s build/web -l 5000
