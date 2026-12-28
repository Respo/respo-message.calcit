import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdir, mkdtemp, rm } from 'node:fs/promises';
import { resolve, join } from 'node:path';
import { pathToFileURL } from 'node:url';
const binary = process.env.CALCIT_BIN ?? 'calcit';
const run = (...args) => execFileSync(binary, args, { encoding: 'utf8', timeout: 60000 });
await mkdir('.calcit', { recursive: true });
const scratch = await mkdtemp(resolve('.calcit/message-render-'));
try {
  const output = join(scratch, 'js-out');
  run('calcit.cirru', '--emit-path', output, 'js');
  run('calcit.cirru', '--reload-fn', 'respo.render.html/make-string', '--emit-path', output, 'js');
  process.env.release = 'true';
  const load = name => import(pathToFileURL(join(output, `${name}.mjs`)).href);
  const c = await load('calcit.core');
  const { comp_message, message_style_of, css_message } = await load('respo-message.comp.message');
  const { comp_messages, comp_messages_typed, message_entries } = await load('respo-message.comp.messages');
  const { update_messages } = await load('respo-message.updater');
  const { clear, create, remove_one, message_action_$q_ } = await load('respo-message.action');
  for (const action of [clear, create, remove_one]) assert.equal(message_action_$q_(action), true);
  for (const other of [c.init_tags(['unknown-action'])['unknown-action'], null, false, 'message/create']) {
    assert.equal(message_action_$q_(other), false);
  }
  const { make_string } = await load('respo.render.html');
  const { store } = await load('respo-message.schema');
  const { comp_container } = await load('respo-message.comp.container');
  assert.match(make_string(comp_container(store)), /Try/);
  const t = c.init_tags(['text', 'time', 'id', 'bottom?']);
  const duplicateMessages = c._$n__$M_(
    'first', c._$n__$M_(t.id, 'same', t.text, 'hello'),
    'duplicate', c._$n__$M_(t.id, 'same', t.text, 'hello'),
    'other', c._$n__$M_(t.id, 'other', t.text, 'world'),
  );
  assert.equal(c.count(message_entries(duplicateMessages)), 2);
  for (const time of [null, 42, 'legacy-invalid-time']) {
    const message = c._$n__$M_(t.id, 'm1', t.text, 'notification', t.time, time);
    const component = comp_message(0, message, c._$n__$M_(), () => null);
    assert.match(make_string(component), /notification/);
  }
  console.log('Generated JavaScript renders messages with missing, numeric, and legacy invalid timestamps.');
  const positioningMessage = c._$n__$M_(t.id, 'position', t.text, 'position', t.time, 0);
  const positioningMessages = c._$n__$M_('position', positioningMessage);
  for (const [options, bottom] of [
    [c._$n__$M_(), false],
    [c._$n__$M_(t['bottom?'], true), true],
    [c._$n__$M_(t['bottom?'], false), false],
    [c._$n__$M_(t['bottom?'], null), false],
    [c._$n__$M_(t['bottom?'], 1), false],
  ]) {
    const html = make_string(comp_messages(positioningMessages, options, () => null));
    assert.match(html, bottom ? /bottom:0/ : /top:0/);
    const item = make_string(comp_message(0, positioningMessage, options, () => null));
    assert.match(item, bottom ? /bottom:8px/ : /top:8px/);
  }
  console.log('Message positioning only uses the bottom layout for true.');
  for (const token of ['nil', 'false']) {
    const messages = c.parse_cirru_edn(`{} (:a $ {} (:id :a) (:token ${token})) (:b $ {} (:id :b) (:token ${token}))`);
    const data = c.parse_cirru_edn(`{} (:id :a) (:token ${token})`);
    const remaining = update_messages(messages, remove_one, data, 'op', 0);
    assert.deepEqual(c.to_js_data(remaining), { b: { id: 'b', token: token === 'nil' ? null : false } });
  }
  for (const id of ['nil', 'false', '0', '|']) {
    const messages = c.parse_cirru_edn(`{} (:a $ {} (:id ${id}) (:text |notification) (:time 0))`);
    assert.match(make_string(comp_messages(messages, c._$n__$M_(), () => null)), /notification/);
  }
  console.log('Generated JavaScript preserves falsey-token ID removal and falsey-ID rendering.');
  const css = c.init_tags(['style', 'opacity', 'border-color', 'outline-color', 'none', 'some', 'blue']);
  const style = c._$n__$M_(css.opacity, 0.5,
    css['border-color'], c._PCT__$o__$o_(c.Option, css.none),
    css['outline-color'], c._PCT__$o__$o_(c.Option, css.some, css.blue));
  const styled = c._$n__$M_(t.id, 'styled', t.text, 'typed style', css.style, style);
  const html = make_string(comp_message(0, styled, c._$n__$M_(), () => null));
  assert.match(html, /opacity:0\.5/);
  assert.match(html, /outline-color:blue/);
  assert.doesNotMatch(html, /border-color:/);
  assert.throws(() => message_style_of(c._$n__$M_(css.style, c._$n__$M_(css.opacity, true))), /decode-map-as/);
  console.log('Checked inline styles preserve scalar/some/none rendering and reject Bool values.');

  // #53: single-line ellipsis layout includes white-space: nowrap
  const { _$starstyle_list_in_nodejs } = await load('respo.css');
  const messageCssText = c.deref(_$starstyle_list_in_nodejs).join('\n');
  assert.match(messageCssText, new RegExp(css_message));
  assert.match(messageCssText, /white-space:\s*nowrap/);
  assert.match(messageCssText, /text-overflow:\s*ellipsis/);
  console.log('Message CSS includes white-space: nowrap for single-line ellipsis.');

  // #88: comp-messages-typed delivers nominal RemoveEvent on click
  const typedTags = c.init_tags(['token', 'click']);
  const typedMessage = c._$n__$M_(t.id, 'typed-id', typedTags.token, 'typed-token', t.text, 'typed hello', t.time, 777);
  const typedMessages = c._$n__$M_('typed-id', typedMessage);
  const events = [];
  const typedComp = comp_messages_typed(typedMessages, c._$n__$M_(), (ev, d) => {
    events.push(ev);
    d('removed');
  });
  const findClick = node => {
    if (!node || typeof node !== 'object') return null;
    if (node.event) {
      const opt = c.get(node.event, typedTags.click);
      if (opt && opt.tag === 'some') return opt.fields[0];
    }
    if (node.tree) return findClick(node.tree);
    if (node.node) return findClick(node.node);
    if (node.fields && node.fields.length > 0) {
      for (const f of node.fields) {
        const hit = findClick(f);
        if (hit) return hit;
      }
    }
    if (node.children) {
      for (const child of c.listToArray(node.children)) {
        const hit = findClick(child);
        if (hit) return hit;
      }
    }
    return null;
  };
  const itemClick = findClick(typedComp);
  assert.ok(itemClick, 'expected click handler on typed message');
  const dispatched = [];
  itemClick(null, op => dispatched.push(op));
  assert.equal(events.length, 1);
  assert.equal(dispatched[0], 'removed');
  assert.equal(events[0].index, 0);
  assert.equal(events[0].time, 777);
  assert.equal(events[0].id.tag, 'some');
  assert.equal(events[0].id.fields[0], 'typed-id');
  assert.equal(events[0].token.tag, 'some');
  assert.equal(events[0].token.fields[0], 'typed-token');
  console.log('comp-messages-typed delivers nominal RemoveEvent with typed id and token.');

  // 0.5.0: polymorphic use-toast / use-messages RespoPlugin hook
  const { bind_states_op, clear_all_ephemeral_refs$bang } = await load('respo.hooks');
  const { update_state_tree } = await load('respo.cursor');
  const { make_states_op } = await load('respo-message.schema');
  const {
    toast_options,
    use_toast,
    use_messages,
    ToastHook_RespoPlugin$impl$ui,
    ToastHook_ToastHookOps$impl$count,
    ToastHook_ToastHookOps$impl$info$bang,
    ToastHook_ToastHookOps$impl$warn$bang,
    ToastHook_ToastHookOps$impl$error$bang,
    ToastOptions_ToastOptionsOps$impl$with_bottom,
    ToastOptions_ToastOptionsOps$impl$with_right,
    ToastOptions_ToastOptionsOps$impl$with_max_items,
  } = await load('respo-message.core');
  clear_all_ephemeral_refs$bang();
  let statesTree = c._$n__$M_();
  const applyOp = op => {
    assert.equal(op.tag, 'states');
    statesTree = update_state_tree(statesTree, op.fields[0], op.fields[1]);
  };
  let opts = toast_options();
  opts = ToastOptions_ToastOptionsOps$impl$with_bottom(opts, true);
  opts = ToastOptions_ToastOptionsOps$impl$with_right(opts, false);
  opts = ToastOptions_ToastOptionsOps$impl$with_max_items(opts, 2);

  let hook = use_toast(bind_states_op(statesTree, make_states_op), opts);
  ToastHook_ToastHookOps$impl$info$bang(hook, 'First toast', applyOp);
  hook = use_toast(bind_states_op(statesTree, make_states_op), opts);
  ToastHook_ToastHookOps$impl$warn$bang(hook, 'Second toast', applyOp);
  hook = use_toast(bind_states_op(statesTree, make_states_op), opts);
  ToastHook_ToastHookOps$impl$error$bang(hook, 'Third toast', applyOp);
  hook = use_messages(bind_states_op(statesTree, make_states_op), opts);
  assert.equal(ToastHook_ToastHookOps$impl$count(hook), 2);

  const pluginUi = ToastHook_RespoPlugin$impl$ui(hook);
  const pluginHtml = make_string(pluginUi);
  assert.doesNotMatch(pluginHtml, /First toast/);
  assert.match(pluginHtml, /Second toast/);
  assert.match(pluginHtml, /Third toast/);
  assert.match(pluginHtml, /bottom:0/);
  assert.match(pluginHtml, /left:0/);

  const toastClick = findClick(pluginUi);
  assert.ok(toastClick, 'expected click handler on rendered ToastHook .ui item');
  toastClick(null, applyOp);
  hook = use_toast(bind_states_op(statesTree, make_states_op), opts);
  assert.equal(ToastHook_ToastHookOps$impl$count(hook), 1);
  clear_all_ephemeral_refs$bang();
  console.log('use-toast / use-messages RespoPlugin renders stack, trims max-items, and removes on click.');
} finally {
  await rm(scratch, { recursive: true, force: true });
}
