-- Demo data for a fictional studio. Run AFTER you have signed up (needs at least one member).
do $$
declare me uuid; p1 uuid; p2 uuid; c1 uuid; c2 uuid; c3 uuid; t1 uuid; t2 uuid; t3 uuid; a1 uuid; a2 uuid;
begin
  select id into me from members order by created_at limit 1;
  if me is null then raise exception 'Sign up in the app first, then run this seed.'; end if;

  insert into programs (name,status,description) values
   ('Spring Product Launch','In Progress','Coordinated launch across social, email and events') returning id into p1;
  insert into programs (name,status,description) values
   ('Brand Awareness Q2','Not Started','Always-on awareness and community growth') returning id into p2;

  insert into campaigns (name,status,priority,program_id,description) values
   ('Launch Teaser Series','In Progress','High',p1,'Three-week social teaser countdown') returning id into c1;
  insert into campaigns (name,status,priority,program_id,description) values
   ('Email Nurture Flow','Not Started','Medium',p1,'5-part welcome and launch emails') returning id into c2;
  insert into campaigns (name,status,priority,program_id,description) values
   ('Creator Partnerships','Review','Medium',p2,'Outreach to micro-influencers') returning id into c3;

  insert into tasks (name,status,priority,campaign_id,assignee_id,due_date,channel,description) values
   ('Shoot teaser footage','Complete','High',c1,me,current_date-6,'Instagram','Half-day studio shoot') returning id into t1;
  insert into tasks (name,status,priority,campaign_id,assignee_id,due_date,channel,description) values
   ('Write teaser captions','In Progress','High',c1,me,current_date+2,'Instagram','Draft 9 captions with CTA') returning id into t2;
  insert into tasks (name,status,priority,campaign_id,assignee_id,due_date,channel,description) values
   ('Design email templates','Not Started','Medium',c2,me,current_date+9,'Email','Header, footer and 5 body layouts') returning id into t3;
  insert into tasks (name,status,priority,campaign_id,assignee_id,due_date,channel) values
   ('Build creator shortlist','Review','Medium',c3,me,current_date+4,'Outreach'),
   ('Finalize launch landing page copy','In Progress','High',c1,me,current_date+5,'Web'),
   ('Set up UTM tracking sheet','Complete','Low',c2,me,current_date-3,'Analytics');

  insert into task_assignees (task_id, member_id) select id, me from tasks;
  insert into subtasks (task_id,name,completed,position) values
   (t2,'Draft week 1 captions',true,0),(t2,'Draft week 2 captions',false,1),(t2,'Legal/brand review',false,2),
   (t3,'Wireframes',false,0),(t3,'Final art',false,1);

  insert into social_accounts (platform,handle,label) values
   ('Instagram','@northwindstudio','Main Instagram') returning id into a1;
  insert into social_accounts (platform,handle,label) values
   ('LinkedIn','northwind-studio','Company LinkedIn') returning id into a2;

  insert into posts (caption,platform,post_date,account_id,account_handle,campaign_id,task_id,collab_brands,created_by) values
   ('Something is coming. 👀 #NorthwindLaunch','Instagram',current_date+1,a1,'@northwindstudio',c1,t2,null,me),
   ('Behind the scenes from this week''s shoot.','Instagram',current_date+3,a1,'@northwindstudio',c1,null,'Lumen Labs',me),
   ('We''re excited to announce our spring launch. Read the story on our blog.','LinkedIn',current_date+5,a2,'northwind-studio',c1,null,null,me),
   ('Meet the team behind the product.','Facebook',current_date+8,null,null,c3,null,null,me);

  insert into calendar_notes (note_date,note,created_by) values
   (current_date+1,'Teaser post (video)',me),(current_date+3,'Behind-the-scenes (carousel)',me),(current_date+5,'Announcement (text + link)',me);

  insert into events (title,event_date,end_date,location,description,event_type,assignee_id) values
   ('Regional Marketing Expo',current_date+14,current_date+16,'Austin, TX','Booth #212, demo station','Expo',me),
   ('Product Launch Day',current_date+21,null,'Online','Go-live, emails and social','Other',me),
   ('Industry Conference Keynote',current_date+35,current_date+36,'Denver, CO','30-minute talk','Conference',me),
   ('Community Sponsorship Meetup',current_date+10,null,'Local venue','Logo placement and swag','Sponsorship',me);
end $$;
