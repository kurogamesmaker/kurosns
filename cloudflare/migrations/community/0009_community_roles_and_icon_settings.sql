-- Persist server-managed community roles and reserve unique role names per community.
-- The icon URL is stored in the existing communities.settings_json document.
INSERT INTO community_roles(id,community_id,name,color,permissions_json,position,is_default)
SELECT lower(hex(randomblob(16))),c.id,'owner','#635BFF','{"all":true}',100,0
FROM communities c
WHERE c.id<>'kuro-sns-official-v1'
  AND NOT EXISTS (SELECT 1 FROM community_roles r WHERE r.community_id=c.id AND lower(r.name)='owner');

INSERT INTO community_roles(id,community_id,name,color,permissions_json,position,is_default)
SELECT lower(hex(randomblob(16))),c.id,'admin','#EF4444','{"all":true,"manageChannels":true,"manageMembers":true,"manageInvites":true,"moderateMessages":true,"sendMessages":true,"attachFiles":true}',80,0
FROM communities c
WHERE NOT EXISTS (SELECT 1 FROM community_roles r WHERE r.community_id=c.id AND lower(r.name)='admin');

INSERT INTO community_roles(id,community_id,name,color,permissions_json,position,is_default)
SELECT lower(hex(randomblob(16))),c.id,'moderator','#3B82F6','{"manageChannels":true,"manageMembers":true,"moderateMessages":true,"sendMessages":true,"attachFiles":true}',40,0
FROM communities c
WHERE NOT EXISTS (SELECT 1 FROM community_roles r WHERE r.community_id=c.id AND lower(r.name)='moderator');

UPDATE community_members
SET role_id=(
  SELECT r.id FROM community_roles r
  WHERE r.community_id=community_members.community_id AND lower(r.name)='owner'
)
WHERE community_id<>'kuro-sns-official-v1'
  AND user_id=(SELECT c.owner_id FROM communities c WHERE c.id=community_members.community_id)
  AND EXISTS (SELECT 1 FROM community_roles r WHERE r.community_id=community_members.community_id AND lower(r.name)='owner');

CREATE UNIQUE INDEX IF NOT EXISTS idx_community_roles_unique_name
  ON community_roles(community_id, lower(name));
