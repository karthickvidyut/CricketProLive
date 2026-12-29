import express from 'express';
import cors from 'cors';
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
import {Server} from 'socket.io';
import {createServer} from 'node:http';
import {randomUUID} from 'node:crypto';

const dir=path.dirname(fileURLToPath(import.meta.url));
const file=path.join(dir,'data.json');
const app=express();
app.use(cors());
app.use(express.json({limit:'25mb'}));

const initial={
 event:{name:'CricketPro Premier League',venue:'Community Cricket Ground, Edison, NJ',date:'2026-12-28',time:'18:00',overs:10},
 players:[],
 teams:[{id:'A',name:'Team A',logo:'',playerIds:[],captainId:null},{id:'B',name:'Team B',logo:'',playerIds:[],captainId:null}],
 teamMaster:[{id:'A',name:'Team A',logo:''},{id:'B',name:'Team B',logo:''}],
 votes:[],
 availability:[],
 awards:{manOfMatch:null,manOfSeries:null,todayPerformer:null},
 match:{status:'Not started',innings:1,battingTeam:'A',score:0,wickets:0,legalBalls:0,balls:[],strikerId:null,nonStrikerId:null,bowlerId:null,review:null},
 undoStack:[]
};
let db=fs.existsSync(file)?JSON.parse(fs.readFileSync(file,'utf8')):initial;
db.event={...initial.event,...db.event};
db.players ||= []; db.votes ||= []; db.availability ||= []; db.teams ||= initial.teams; db.teams=db.teams.slice(0,2); db.teamMaster ||= db.teams.map(({id,name,logo})=>({id,name,logo:logo||''})); db.teams=db.teams.map(t=>({...t,logo:t.logo||db.teamMaster.find(x=>x.id===t.id)?.logo||'',playerIds:t.playerIds||[]})); db.awards ||= initial.awards;
db.match={...initial.match,...db.match,balls:db.match?.balls||[]};
db.undoStack ||= [];
const save=()=>fs.writeFileSync(file,JSON.stringify(db,null,2));
const http=createServer(app);
const io=new Server(http,{cors:{origin:'*'}});
const publish=()=>{save();io.emit('state',db)};
const bad=(res,status,error)=>res.status(status).json({error});
const player=id=>db.players.find(p=>p.id===id);

app.get('/api/state',(q,s)=>s.json(db));
app.post('/api/event',(q,s)=>{db.event={...db.event,...q.body};publish();s.json(db.event)});
app.post('/api/register',(q,s)=>{
 const {name,email,phone,photo,role}=q.body;
 if(!String(name||'').trim())return bad(s,400,'Player name is required');
 if(!String(email||'').trim())return bad(s,400,'Email is required');
 
 if(db.players.some(p=>p.email?.toLowerCase()===String(email).trim().toLowerCase()))return bad(s,409,'This email is already registered');
 const p={id:randomUUID(),name:String(name).trim(),email:String(email).trim(),phone:String(phone||'').trim(),photo:photo||'',role:role||'Batter',runs:0,ballsFaced:0};
 db.players.push(p);publish();s.json(p);
});
app.post('/api/player/lookup',(q,s)=>{
 const email=String(q.body?.email||'').trim().toLowerCase();
 if(!email)return bad(s,400,'Enter the player email or unique identifier');
 const found=db.players.find(p=>String(p.email||'').trim().toLowerCase()===email);
 if(!found)return s.json({registered:false});
 s.json({registered:true,player:{id:found.id,name:found.name,email:found.email,photo:found.photo||'',role:found.role||'Player'},availability:db.availability.find(v=>v.email===email)||null});
});
app.post('/api/availability',(q,s)=>{
 const email=String(q.body?.email||'').trim().toLowerCase(),answer=q.body?.answer;
 const found=db.players.find(p=>p.email?.toLowerCase()===email);
 if(!found)return bad(s,404,'Register this player before submitting availability');
 if(!['Yes','No'].includes(answer))return bad(s,400,'Choose Yes or No');
 const prior=db.availability.find(v=>v.email===email);
 if(prior){prior.answer=answer;prior.updatedAt=new Date().toISOString();}
 else db.availability.push({id:randomUUID(),playerId:found.id,name:found.name,email,answer,updatedAt:new Date().toISOString()});
 publish();s.json({ok:true,answer});
});
app.post('/api/vote',(q,s)=>{
 const {playerId,voter}=q.body;
 if(!player(playerId))return bad(s,404,'Player not found');
 if(!String(voter||'').trim())return bad(s,400,'Voter identifier required');
 if(db.votes.some(v=>v.voter.toLowerCase()===String(voter).trim().toLowerCase()))return bad(s,409,'This voter has already voted');
 db.votes.push({id:randomUUID(),playerId,voter:String(voter).trim()});publish();s.json({ok:true});
});
app.post('/api/team/name',(q,s)=>{
 const t=db.teams.find(x=>x.id===q.body.teamId);
 if(!t)return bad(s,404,'Team not found');
 if(!String(q.body.name||'').trim())return bad(s,400,'Team name required');
 t.name=String(q.body.name).trim();publish();s.json(t);
});
app.post('/api/team/master',(q,s)=>{
 const {teamId,name,logo}=q.body||{};
 const master=db.teamMaster.find(t=>t.id===teamId);
 const team=db.teams.find(t=>t.id===teamId);
 if(!master||!team)return bad(s,404,'Only the two master teams can be edited');
 if(name!==undefined){const value=String(name||'').trim();if(!value)return bad(s,400,'Team name is required');master.name=value;team.name=value;}
 if(logo!==undefined){master.logo=String(logo||'');team.logo=master.logo;}
 publish();s.json({teamMaster:db.teamMaster,teams:db.teams});
});
app.post('/api/team/assign',(q,s)=>{
 const {playerId,teamId}=q.body;
 if(!player(playerId))return bad(s,404,'Player not found');
 db.teams.forEach(t=>t.playerIds=t.playerIds.filter(x=>x!==playerId));
 const t=db.teams.find(x=>x.id===teamId);
 if(t)t.playerIds.push(playerId);
 publish();s.json(db.teams);
});
app.post('/api/team/swap',(q,s)=>{
 const {playerId,teamId}=q.body;
 if(!player(playerId))return bad(s,404,'Player not found');
 const target=db.teams.find(t=>t.id===teamId);
 if(!target)return bad(s,404,'Target team not found');
 db.teams.forEach(t=>t.playerIds=t.playerIds.filter(id=>id!==playerId));
 target.playerIds.push(playerId);publish();s.json(db.teams);
});
app.post('/api/team/reshuffle',(q,s)=>{
 const voted=[...new Set(db.availability.filter(v=>v.answer==='Yes').map(v=>v.playerId))].filter(id=>player(id));
 if(!voted.length)return bad(s,400,'No voted players to allocate');
 db.teams.forEach(t=>t.playerIds=[]);
 voted.sort((a,b)=>db.votes.filter(v=>v.playerId===b).length-db.votes.filter(v=>v.playerId===a).length);
 voted.forEach((id,index)=>db.teams[index%2].playerIds.push(id));
 publish();s.json(db.teams);
});
app.post('/api/awards',(q,s)=>{
 const {manOfMatch,manOfSeries,todayPerformer}=q.body||{};
 for(const id of [manOfMatch,manOfSeries,todayPerformer])if(id&&!player(id))return bad(s,400,'Award recipient not found');
 db.awards={manOfMatch:manOfMatch||null,manOfSeries:manOfSeries||null,todayPerformer:todayPerformer||null};
 publish();s.json(db.awards);
});
app.post('/api/team/captain',(q,s)=>{
 const t=db.teams.find(x=>x.id===q.body.teamId);
 if(!t)return bad(s,404,'Team not found');
 t.captainId=q.body.playerId||null;publish();s.json(t);
});
app.post('/api/match/start',(q,s)=>{
 const {strikerId,nonStrikerId,bowlerId,battingTeam}=q.body;
 if(strikerId!==undefined&&!player(strikerId))return bad(s,400,'Select a valid striker');
 if(nonStrikerId!==undefined&&!player(nonStrikerId))return bad(s,400,'Select a valid non-striker');
 if(strikerId&&strikerId===nonStrikerId)return bad(s,400,'Striker and non-striker must be different players');
 if(bowlerId!==undefined&&!player(bowlerId))return bad(s,400,'Select a valid bowler');
 if(battingTeam!==undefined&&!db.teams.some(t=>t.id===battingTeam))return bad(s,400,'Select a valid batting team');
 Object.assign(db.match,q.body,{status:'Live'});publish();s.json(db.match);
});
app.post('/api/ball',(q,s)=>{
 const m=db.match;
 if(m.status!=='Live')return bad(s,400,'Start the match first');
 if(!m.strikerId||!m.nonStrikerId||!m.bowlerId)return bad(s,400,'Select striker, non-striker and bowler before scoring');
 const payload=q.body||{};
 if(payload.nextBatterId&&!player(payload.nextBatterId))return bad(s,400,'Replacement batter not found');
 const extra=payload.extra||null;
 const wicket=Boolean(payload.wicket);
 const runs=extra?0:Math.max(0,Number(payload.runs||0));
 const extraRuns=extra==='wide'?1:extra==='no-ball'?0:Math.max(0,Number(payload.extraRuns||0));
 const legal=!['wide','no-ball'].includes(extra);
 const striker=player(m.strikerId);
 const before={match:JSON.parse(JSON.stringify(m)),players:JSON.parse(JSON.stringify(db.players))};
 db.undoStack.push(before);
 const b={id:randomUUID(),innings:m.innings||1,over:Math.floor((m.legalBalls||0)/6),ballInOver:(m.legalBalls||0)%6+1,runs,extra,extraRuns,wicket,dismissal:payload.dismissal||null,dismissedPlayerId:payload.dismissedPlayerId||m.strikerId,createdAt:new Date().toISOString(),strikerId:m.strikerId,bowlerId:m.bowlerId};
 m.balls.push(b);
 m.score+=runs+extraRuns;
 if(wicket){
  m.wickets++;
  const dismissed=player(b.dismissedPlayerId);
  if(dismissed){dismissed.out=true;dismissed.dismissal=b.dismissal||'Out';}
  if(b.dismissedPlayerId===m.strikerId)m.strikerId=null;
  else if(b.dismissedPlayerId===m.nonStrikerId)m.nonStrikerId=null;
 }
 if(striker&&extra!=='wide'){
  striker.runs=(striker.runs||0)+runs;
  striker.ballsFaced=(striker.ballsFaced||0)+1;
 }
 if(legal)m.legalBalls++;
 if(!wicket&&runs%2===1)[m.strikerId,m.nonStrikerId]=[m.nonStrikerId,m.strikerId];
 if(legal&&m.legalBalls%6===0)[m.strikerId,m.nonStrikerId]=[m.nonStrikerId,m.strikerId];
 if(wicket&&payload.nextBatterId){
  if(!player(payload.nextBatterId))return bad(s,400,'Replacement batter not found');
  if(!m.strikerId)m.strikerId=payload.nextBatterId;else if(!m.nonStrikerId)m.nonStrikerId=payload.nextBatterId;
 }
 publish();s.json(m);
});
app.post('/api/match/next-innings',(q,s)=>{if(db.match.innings>=2)return bad(s,400,'This match already has two innings');const nextTeam=db.teams.find(t=>t.id!==db.match.battingTeam);db.match={...db.match,status:'Not started',innings:2,battingTeam:nextTeam?.id||'B',score:0,wickets:0,legalBalls:0,strikerId:null,nonStrikerId:null,bowlerId:null};publish();s.json(db.match)});
app.post('/api/undo',(q,s)=>{
 const previous=db.undoStack.pop();
 if(!previous)return bad(s,400,'There is no delivery to undo');
 db.match=previous.match;db.players=previous.players;publish();s.json(db.match);
});
app.post('/api/review',(q,s)=>{db.match.review={id:randomUUID(),...q.body,createdAt:new Date().toISOString()};publish();s.json(db.match.review)});
app.post('/api/match/end',(q,s)=>{db.match.status='Completed';publish();s.json(db.match)});
app.use(express.static(path.join(dir,'../dist')));
app.get('*',(q,s)=>{const p=path.join(dir,'../dist/index.html');fs.existsSync(p)?s.sendFile(p):s.status(404).send('Build the web client first.')});
io.on('connection',s=>s.emit('state',db));
http.listen(process.env.PORT||4000,()=>console.log('CricketPro server listening'));
