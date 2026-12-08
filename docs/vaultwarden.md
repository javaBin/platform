# Vaultwarden (vault.javazone.no)

Runs on the legacy CDK stack `vaultwardenstack` (cluster `vaultwarden`). Not managed by this repo. The image, the runbook and the rollback steps live in `javaBin/vaultwarden-image`: see its README ("Current deployment", "Rollback runbook").

## WARNING: stack drift

The CloudFormation stack still points at the old 1.34.3 CDK asset image. **A `cdk deploy` or any update of `vaultwardenstack` rolls the service back to 1.34.3** and can break the live database schema (migrated to 1.37.5, so 1.34.3 is not guaranteed to run on it).

Manual changes that are not in CloudFormation:
- Task definition revisions :12 and :13 of `vaultwardenstackTaskDef8E934C6A` (the live one is :13).
- Service deployment configuration: stop-first, AZ rebalancing disabled.
- Inline IAM policy `ecr-pull-javabin-vaultwarden` on the stack's execution role (ECR pull on `javabin-vaultwarden`).

Before any change to `vaultwardenstack`: fix its image reference to the `javabin-vaultwarden` digest, or retire the stack, and then reconcile the drift above.

## Why `ecs-deploy.sh` could not do the cutover
`scripts/ecs-deploy.sh` only swaps the image inside a repository the family already uses. The family pulled from the CDK asset repository, so the cutover registered the revision directly, with the same transform.
