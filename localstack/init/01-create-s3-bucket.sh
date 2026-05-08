#!/bin/sh
set -e

awslocal s3 mb s3://microservices-local-bucket || true
