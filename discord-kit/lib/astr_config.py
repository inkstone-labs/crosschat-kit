# -*- coding: utf-8 -*-
"""AstrBot 配置写入器：接任意 OpenAI 兼容模型、接 Discord。只改 cmd_config.json，改前自动备份。"""
import argparse, json, os, shutil, sys, time

def load(p):
    with open(p, encoding='utf-8-sig') as f:
        return json.load(f)

def save(p, j):
    bak = p + '.bak.' + time.strftime('%Y%m%d-%H%M%S')
    shutil.copy2(p, bak)
    with open(p, 'w', encoding='utf-8') as f:
        json.dump(j, f, ensure_ascii=False, indent=2)
    return bak

def cfg_path(d):
    return os.path.join(d, 'astrbot', 'data', 'cmd_config.json')

def upsert(lst, item, key='id'):
    for i, e in enumerate(lst):
        if e.get(key) == item[key]:
            lst[i] = {**e, **item}; return 'updated'
    lst.append(item); return 'added'

def cmd_model(a):
    p = cfg_path(a.dir); j = load(p)
    key = open(a.key_file, encoding='utf-8-sig').read().strip() if a.key_file else ''
    src_id = a.source or a.name
    src = {'id': src_id, 'provider': 'openai_chat_completion', 'type': 'openai_chat_completion',
           'provider_type': 'openai_chat_completion', 'enable': True, 'api_base': a.base,
           'key': [key] if key else [], 'timeout': 120, 'proxy': a.proxy or '', 'custom_headers': {}}
    j.setdefault('provider_sources', [])
    r1 = upsert(j['provider_sources'], src)
    pid = src_id + '/' + a.model
    prov = {'id': pid, 'enable': True, 'provider_source_id': src_id, 'model': a.model,
            'modalities': a.modalities.split(','), 'custom_extra_body': {}}
    j.setdefault('provider', [])
    r2 = upsert(j['provider'], prov)
    if a.set_default:
        j.setdefault('provider_settings', {})['provider_pool'] = [pid]
    bak = save(p, j)
    print(f'模型 {pid} {r2}；来源 {src_id} {r1}；默认={a.set_default}')
    print('备份:', bak)

def cmd_discord(a):
    p = cfg_path(a.dir); j = load(p)
    tok = open(a.token_file, encoding='utf-8-sig').read().strip()
    if not tok: sys.exit('token 文件是空的')
    item = {'id': a.name, 'type': 'discord', 'enable': True, 'token': tok,
            'discord_proxy': a.proxy or '', 'discord_command_register': True,
            'discord_activity_name': a.activity or 'AstrBot', 'discord_allow_bot_messages': False}
    j.setdefault('platform', [])
    r = upsert(j['platform'], item)
    bak = save(p, j)
    print(f'Discord 平台 {a.name} {r}；代理={a.proxy or "(直连)"}')
    print('备份:', bak)


def cmd_persona(a):
    p = cfg_path(a.dir); j = load(p)
    name = (a.name or '助手').strip()
    extra = (a.prompt or '').strip()
    base = (f'你是{name}。' if name else '')
    text = (a.system or '').strip()
    if not text:
        text = base + ('你说话简短、温和，不说套话，不知道就说不知道。' if not extra else extra)
    elif extra:
        text = text + '\n' + extra
    ag = j.setdefault('agent', {}).setdefault('config', {})
    per = ag.setdefault('persona', {})
    per['persona_id'] = a.persona_id or 'default'
    per['system_prompt'] = text
    bak = save(p, j)
    out = os.path.join(a.dir, 'private', 'persona.txt')
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, 'w', encoding='utf-8').write(text)
    print(f'人设已写入（{len(text)} 字）：{name}')
    print('以后要改：浏览器打开后台 → 配置 → 人格（persona）→ 系统提示词')
    print('文件副本：' + out)
    print('备份：' + bak)
def cmd_list(a):
    j = load(cfg_path(a.dir))
    print('== 模型来源 ==')
    for s in j.get('provider_sources', []):
        print(' ', s.get('id'), '|', s.get('provider'), '|', s.get('api_base'))
    print('== 模型 ==')
    for m in j.get('provider', []):
        print(' ', m.get('id'), '| enable=', m.get('enable'), '|', m.get('modalities'))
    print('== 平台 ==')
    for pl in j.get('platform', []):
        print(' ', pl.get('id'), '|', pl.get('type'), '| enable=', pl.get('enable'))
    print('== 当前限定 ==', j.get('provider_settings', {}).get('provider_pool'))

ap = argparse.ArgumentParser()
sub = ap.add_subparsers(dest='cmd', required=True)
m = sub.add_parser('set-model'); m.add_argument('--dir', required=True); m.add_argument('--name', required=True)
m.add_argument('--base', required=True); m.add_argument('--model', required=True)
m.add_argument('--key-file', default=''); m.add_argument('--proxy', default='')
m.add_argument('--source', default=''); m.add_argument('--modalities', default='text')
m.add_argument('--set-default', action='store_true'); m.set_defaults(fn=cmd_model)
d = sub.add_parser('add-discord'); d.add_argument('--dir', required=True); d.add_argument('--token-file', required=True)
d.add_argument('--name', default='discord'); d.add_argument('--proxy', default=''); d.add_argument('--activity', default=''); d.set_defaults(fn=cmd_discord)
pe = sub.add_parser('set-persona'); pe.add_argument('--dir', required=True); pe.add_argument('--name', default='');
pe.add_argument('--prompt', default=''); pe.add_argument('--system', default=''); pe.add_argument('--persona-id', dest='persona_id', default=''); pe.set_defaults(fn=cmd_persona)
l = sub.add_parser('list'); l.add_argument('--dir', required=True); l.set_defaults(fn=cmd_list)
a = ap.parse_args(); a.fn(a)