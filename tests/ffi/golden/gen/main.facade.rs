// Wygenerowane przez `hackerc hlib build --ffi` - NIE EDYTUJ RECZNIE.
#![allow(dead_code, unused_imports, unused_mut, unused_variables, non_snake_case, unused_unsafe, clippy::all)]
use crate::*;
use std::os::raw::c_char;

thread_local! {
    static HKS_RET: std::cell::RefCell<std::ffi::CString> = std::cell::RefCell::new(std::ffi::CString::default());
}

unsafe fn hks_cstr(p: *const c_char) -> String {
    if p.is_null() { String::new() } else { std::ffi::CStr::from_ptr(p).to_string_lossy().into_owned() }
}

fn hks_ret_str(s: String) -> *const c_char {
    let c = std::ffi::CString::new(s.replace('\0', "")).unwrap_or_default();
    HKS_RET.with(|r| { *r.borrow_mut() = c; r.borrow().as_ptr() })
}

fn hks_box<T>(v: T) -> i64 { std::boxed::Box::into_raw(std::boxed::Box::new(v)) as i64 }
fn hks_ptr<T>(r: &mut T) -> i64 { r as *mut T as i64 }
unsafe fn hks_ref<'a, T>(h: i64) -> &'a mut T { &mut *(h as *mut T) }
unsafe fn hks_free<T>(h: i64) { if h != 0 { drop(std::boxed::Box::from_raw(h as *mut T)); } }

// pola rekurencyjne transpiler owija w Box / Option<Box>; te cechy ukrywaja roznice
trait HksBorrow<T> { fn hks_borrow(&mut self) -> &mut T; }
impl<T> HksBorrow<T> for T { fn hks_borrow(&mut self) -> &mut T { self } }
impl<T> HksBorrow<T> for std::boxed::Box<T> { fn hks_borrow(&mut self) -> &mut T { &mut **self } }
trait HksFrom<T> { fn hks_from(v: T) -> Self; }
impl<T> HksFrom<T> for T { fn hks_from(v: T) -> T { v } }
impl<T> HksFrom<T> for std::boxed::Box<T> { fn hks_from(v: T) -> std::boxed::Box<T> { std::boxed::Box::new(v) } }
impl<T> HksFrom<Option<T>> for Option<std::boxed::Box<T>> { fn hks_from(v: Option<T>) -> Option<std::boxed::Box<T>> { v.map(std::boxed::Box::new) } }
trait HksOwn<T> { fn hks_own(&self) -> T; }
impl<T: Clone> HksOwn<T> for T { fn hks_own(&self) -> T { self.clone() } }
impl<T: Clone> HksOwn<T> for std::boxed::Box<T> { fn hks_own(&self) -> T { (**self).clone() } }
impl<T: Clone> HksOwn<Option<T>> for Option<std::boxed::Box<T>> { fn hks_own(&self) -> Option<T> { self.as_ref().map(|b| (**b).clone()) } }

#[no_mangle]
pub unsafe extern "C" fn hksffi_t_make_node(a0: *const std::os::raw::c_char) -> i64 {
    let r = make_node(&mut hks_cstr(a0));
    hks_box(r)
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_bump(a0: i64, a1: i64) -> i64 {
    let r = bump(hks_ref::<Point>(a0), a1);
    r
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_sum_list(a0: i64) -> i64 {
    let r = sum_list(hks_ref::<Vec<i64>>(a0));
    r
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_opt_len(a0: i64) -> i64 {
    let r = opt_len(hks_ref::<Option<String>>(a0).clone());
    r
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_fetch(a0: *const std::os::raw::c_char) -> i64 {
    let r = hks_block_on(fetch(&mut hks_cstr(a0)));
    hks_box(r)
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_ident_Int(a0: i64) -> i64 {
    let r = ident::<i64>(a0);
    r
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_ident_Str(a0: *const std::os::raw::c_char) -> *const std::os::raw::c_char {
    let r = ident::<String>(hks_cstr(a0));
    hks_ret_str(r)
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_first_Float(a0: i64) -> f64 {
    let r = first::<f64>(hks_ref::<Vec<f64>>(a0));
    r
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_mk_chan(a0: i64) -> i64 {
    let r = mk_chan(a0);
    hks_box(r)
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_area(a0: i64) -> i64 {
    let r = area(hks_ref::<Shape>(a0));
    r
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_cfg(a0: i64) -> i64 {
    let r = cfg(hks_ref::<std::collections::HashMap<String, Vec<i64>>>(a0));
    r
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_List_Int_free(a0: i64) {
    hks_free::<std::collections::HashMap<String, Vec<i64>>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_List_Int_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<std::collections::HashMap<String, Vec<i64>>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_List_Int_new() -> i64 {
    hks_box(<std::collections::HashMap<String, Vec<i64>>>::new())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_List_Int_len(a0: i64) -> i64 {
    hks_ref::<std::collections::HashMap<String, Vec<i64>>>(a0).len() as i64
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_List_Int_clear(a0: i64) {
    hks_ref::<std::collections::HashMap<String, Vec<i64>>>(a0).clear();
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_List_Int_insert(a0: i64, a1: *const std::os::raw::c_char, a2: i64) {
    hks_ref::<std::collections::HashMap<String, Vec<i64>>>(a0).insert(hks_cstr(a1), hks_ref::<Vec<i64>>(a2).clone());
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_List_Int_contains(a0: i64, a1: *const std::os::raw::c_char) -> bool {
    hks_ref::<std::collections::HashMap<String, Vec<i64>>>(a0).contains_key(&hks_cstr(a1))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_List_Int_remove(a0: i64, a1: *const std::os::raw::c_char) -> bool {
    hks_ref::<std::collections::HashMap<String, Vec<i64>>>(a0).remove(&hks_cstr(a1)).is_some()
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_List_Int_get(a0: i64, a1: *const std::os::raw::c_char) -> i64 {
    match hks_ref::<std::collections::HashMap<String, Vec<i64>>>(a0).get_mut(&hks_cstr(a1)) { Some(x) => hks_ptr(x), None => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_List_Int_keys(a0: i64) -> i64 {
    hks_box(hks_ref::<std::collections::HashMap<String, Vec<i64>>>(a0).keys().cloned().collect::<Vec<String>>())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_List_Int_values(a0: i64) -> i64 {
    hks_box(hks_ref::<std::collections::HashMap<String, Vec<i64>>>(a0).values().cloned().collect::<Vec<Vec<i64>>>())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_List_Int_free(a0: i64) {
    hks_free::<Vec<Vec<i64>>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_List_Int_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Vec<Vec<i64>>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_List_Int_new() -> i64 {
    hks_box(Vec::<Vec<i64>>::new())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_List_Int_len(a0: i64) -> i64 {
    hks_ref::<Vec<Vec<i64>>>(a0).len() as i64
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_List_Int_clear(a0: i64) {
    hks_ref::<Vec<Vec<i64>>>(a0).clear();
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_List_Int_push(a0: i64, a1: i64) {
    hks_ref::<Vec<Vec<i64>>>(a0).push(hks_ref::<Vec<i64>>(a1).clone());
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_List_Int_get(a0: i64, a1: i64) -> i64 {
    match hks_ref::<Vec<Vec<i64>>>(a0).get_mut(a1 as usize) { Some(x) => hks_ptr(x), None => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_List_Int_set(a0: i64, a1: i64, a2: i64) {
    if let Some(x) = hks_ref::<Vec<Vec<i64>>>(a0).get_mut(a1 as usize) { *x = hks_ref::<Vec<i64>>(a2).clone(); }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_List_Int_insert(a0: i64, a1: i64, a2: i64) {
    let v = hks_ref::<Vec<Vec<i64>>>(a0); let i = (a1 as usize).min(v.len()); v.insert(i, hks_ref::<Vec<i64>>(a2).clone());
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_List_Int_pop(a0: i64) -> i64 {
    match hks_ref::<Vec<Vec<i64>>>(a0).pop() { Some(x) => hks_box(x), None => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_List_Int_remove(a0: i64, a1: i64) -> i64 {
    let v = hks_ref::<Vec<Vec<i64>>>(a0); if (a1 as usize) < v.len() { let x = v.remove(a1 as usize); hks_box(x) } else { 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Str_free(a0: i64) {
    hks_free::<Vec<String>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Str_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Vec<String>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Str_new() -> i64 {
    hks_box(Vec::<String>::new())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Str_len(a0: i64) -> i64 {
    hks_ref::<Vec<String>>(a0).len() as i64
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Str_clear(a0: i64) {
    hks_ref::<Vec<String>>(a0).clear();
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Str_push(a0: i64, a1: *const std::os::raw::c_char) {
    hks_ref::<Vec<String>>(a0).push(hks_cstr(a1));
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Str_get(a0: i64, a1: i64) -> *const std::os::raw::c_char {
    match hks_ref::<Vec<String>>(a0).get_mut(a1 as usize) { Some(x) => hks_ret_str((x).clone()), None => hks_ret_str(String::new()) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Str_set(a0: i64, a1: i64, a2: *const std::os::raw::c_char) {
    if let Some(x) = hks_ref::<Vec<String>>(a0).get_mut(a1 as usize) { *x = hks_cstr(a2); }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Str_insert(a0: i64, a1: i64, a2: *const std::os::raw::c_char) {
    let v = hks_ref::<Vec<String>>(a0); let i = (a1 as usize).min(v.len()); v.insert(i, hks_cstr(a2));
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Str_pop(a0: i64) -> *const std::os::raw::c_char {
    match hks_ref::<Vec<String>>(a0).pop() { Some(x) => hks_ret_str(x), None => hks_ret_str(String::new()) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Str_remove(a0: i64, a1: i64) -> *const std::os::raw::c_char {
    let v = hks_ref::<Vec<String>>(a0); if (a1 as usize) < v.len() { let x = v.remove(a1 as usize); hks_ret_str(x) } else { hks_ret_str(String::new()) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Chan_Int_free(a0: i64) {
    hks_free::<HksChan<i64>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Chan_Int_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<HksChan<i64>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Chan_Int_new(a0: i64) -> i64 {
    hks_box(<HksChan<i64>>::new(a0))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Chan_Int_send(a0: i64, a1: i64) -> bool {
    hks_block_on(hks_ref::<HksChan<i64>>(a0).send(a1))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Chan_Int_recv(a0: i64) -> i64 {
    hks_box(hks_block_on(hks_ref::<HksChan<i64>>(a0).recv()))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Chan_Int_close(a0: i64) {
    hks_ref::<HksChan<i64>>(a0).close();
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Int_free(a0: i64) {
    hks_free::<Option<i64>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Int_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Option<i64>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Int_none() -> i64 {
    hks_box(None::<i64>)
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Int_some(a0: i64) -> i64 {
    hks_box(Some(a0))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Int_is_some(a0: i64) -> bool {
    hks_ref::<Option<i64>>(a0).is_some()
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Int_get(a0: i64) -> i64 {
    match hks_ref::<Option<i64>>(a0).as_mut() { Some(x) => (*x).clone(), None => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Float_free(a0: i64) {
    hks_free::<Vec<f64>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Float_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Vec<f64>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Float_new() -> i64 {
    hks_box(Vec::<f64>::new())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Float_len(a0: i64) -> i64 {
    hks_ref::<Vec<f64>>(a0).len() as i64
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Float_clear(a0: i64) {
    hks_ref::<Vec<f64>>(a0).clear();
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Float_push(a0: i64, a1: f64) {
    hks_ref::<Vec<f64>>(a0).push(a1);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Float_get(a0: i64, a1: i64) -> f64 {
    match hks_ref::<Vec<f64>>(a0).get_mut(a1 as usize) { Some(x) => (*x).clone(), None => 0.0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Float_set(a0: i64, a1: i64, a2: f64) {
    if let Some(x) = hks_ref::<Vec<f64>>(a0).get_mut(a1 as usize) { *x = a2; }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Float_insert(a0: i64, a1: i64, a2: f64) {
    let v = hks_ref::<Vec<f64>>(a0); let i = (a1 as usize).min(v.len()); v.insert(i, a2);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Float_pop(a0: i64) -> f64 {
    match hks_ref::<Vec<f64>>(a0).pop() { Some(x) => x, None => 0.0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Float_remove(a0: i64, a1: i64) -> f64 {
    let v = hks_ref::<Vec<f64>>(a0); if (a1 as usize) < v.len() { let x = v.remove(a1 as usize); x } else { 0.0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Result_Int_Str_free(a0: i64) {
    hks_free::<Result<i64, String>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Result_Int_Str_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Result<i64, String>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Result_Int_Str_ok(a0: i64) -> i64 {
    hks_box(Ok::<i64, String>(a0))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Result_Int_Str_err(a0: *const std::os::raw::c_char) -> i64 {
    hks_box(Err::<i64, String>(hks_cstr(a0)))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Result_Int_Str_is_ok(a0: i64) -> bool {
    hks_ref::<Result<i64, String>>(a0).is_ok()
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Result_Int_Str_ok_value(a0: i64) -> i64 {
    match hks_ref::<Result<i64, String>>(a0) { Ok(x) => (*x).clone(), Err(_) => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Result_Int_Str_err_value(a0: i64) -> *const std::os::raw::c_char {
    match hks_ref::<Result<i64, String>>(a0) { Err(x) => hks_ret_str((x).clone()), Ok(_) => hks_ret_str(String::new()) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Str_free(a0: i64) {
    hks_free::<Option<String>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Str_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Option<String>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Str_none() -> i64 {
    hks_box(None::<String>)
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Str_some(a0: *const std::os::raw::c_char) -> i64 {
    hks_box(Some(hks_cstr(a0)))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Str_is_some(a0: i64) -> bool {
    hks_ref::<Option<String>>(a0).is_some()
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Str_get(a0: i64) -> *const std::os::raw::c_char {
    match hks_ref::<Option<String>>(a0).as_mut() { Some(x) => hks_ret_str((x).clone()), None => hks_ret_str(String::new()) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Int_free(a0: i64) {
    hks_free::<Vec<i64>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Int_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Vec<i64>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Int_new() -> i64 {
    hks_box(Vec::<i64>::new())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Int_len(a0: i64) -> i64 {
    hks_ref::<Vec<i64>>(a0).len() as i64
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Int_clear(a0: i64) {
    hks_ref::<Vec<i64>>(a0).clear();
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Int_push(a0: i64, a1: i64) {
    hks_ref::<Vec<i64>>(a0).push(a1);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Int_get(a0: i64, a1: i64) -> i64 {
    match hks_ref::<Vec<i64>>(a0).get_mut(a1 as usize) { Some(x) => (*x).clone(), None => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Int_set(a0: i64, a1: i64, a2: i64) {
    if let Some(x) = hks_ref::<Vec<i64>>(a0).get_mut(a1 as usize) { *x = a2; }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Int_insert(a0: i64, a1: i64, a2: i64) {
    let v = hks_ref::<Vec<i64>>(a0); let i = (a1 as usize).min(v.len()); v.insert(i, a2);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Int_pop(a0: i64) -> i64 {
    match hks_ref::<Vec<i64>>(a0).pop() { Some(x) => x, None => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Int_remove(a0: i64, a1: i64) -> i64 {
    let v = hks_ref::<Vec<i64>>(a0); if (a1 as usize) < v.len() { let x = v.remove(a1 as usize); x } else { 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Int_Str_free(a0: i64) {
    hks_free::<Pair<i64, String>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Int_Str_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Pair<i64, String>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Int_Str_get_a(a0: i64) -> i64 {
    (*&mut hks_ref::<Pair<i64, String>>(a0).a).clone()
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Int_Str_set_a(a0: i64, a1: i64) {
    hks_ref::<Pair<i64, String>>(a0).a = a1;
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Int_Str_get_b(a0: i64) -> *const std::os::raw::c_char {
    hks_ret_str((&mut hks_ref::<Pair<i64, String>>(a0).b).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Int_Str_set_b(a0: i64, a1: *const std::os::raw::c_char) {
    hks_ref::<Pair<i64, String>>(a0).b = HksFrom::hks_from(hks_cstr(a1));
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Int_Str_new(a0: i64, a1: *const std::os::raw::c_char) -> i64 {
    { type T_ = Pair<i64, String>; hks_box(T_ { a: a0, b: HksFrom::hks_from(hks_cstr(a1)) }) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Int_Str_swap(a0: i64) -> i64 {
    let r = hks_ref::<Pair<i64, String>>(a0).swap();
    hks_box(r)
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Str_Int_free(a0: i64) {
    hks_free::<Pair<String, i64>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Str_Int_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Pair<String, i64>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Str_Int_get_a(a0: i64) -> *const std::os::raw::c_char {
    hks_ret_str((&mut hks_ref::<Pair<String, i64>>(a0).a).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Str_Int_set_a(a0: i64, a1: *const std::os::raw::c_char) {
    hks_ref::<Pair<String, i64>>(a0).a = HksFrom::hks_from(hks_cstr(a1));
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Str_Int_get_b(a0: i64) -> i64 {
    (*&mut hks_ref::<Pair<String, i64>>(a0).b).clone()
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Str_Int_set_b(a0: i64, a1: i64) {
    hks_ref::<Pair<String, i64>>(a0).b = a1;
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Str_Int_new(a0: *const std::os::raw::c_char, a1: i64) -> i64 {
    { type T_ = Pair<String, i64>; hks_box(T_ { a: HksFrom::hks_from(hks_cstr(a0)), b: a1 }) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Pair_Str_Int_swap(a0: i64) -> i64 {
    let r = hks_ref::<Pair<String, i64>>(a0).swap();
    hks_box(r)
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Shape_free(a0: i64) {
    hks_free::<Shape>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Shape_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Shape>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Shape_tag(a0: i64) -> i64 {
    match &*hks_ref::<Shape>(a0) { Shape::Circle(..) => 0, Shape::Rect(..) => 1, Shape::Empty => 2, Shape::Named(..) => 3, Shape::Tree(..) => 4 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Shape_Circle(a0: i64) -> i64 {
    { type T_ = Shape; hks_box(T_::Circle(a0)) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Shape_Circle_get_0(a0: i64) -> i64 {
    match hks_ref::<Shape>(a0) { Shape::Circle(x) => (*x).clone(), _ => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Shape_Rect(a0: i64, a1: i64) -> i64 {
    { type T_ = Shape; hks_box(T_::Rect(a0, a1)) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Shape_Rect_get_0(a0: i64) -> i64 {
    match hks_ref::<Shape>(a0) { Shape::Rect(x, _) => (*x).clone(), _ => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Shape_Rect_get_1(a0: i64) -> i64 {
    match hks_ref::<Shape>(a0) { Shape::Rect(_, x) => (*x).clone(), _ => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Shape_Empty() -> i64 {
    { type T_ = Shape; hks_box(T_::Empty) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Shape_Named(a0: *const std::os::raw::c_char) -> i64 {
    { type T_ = Shape; hks_box(T_::Named(HksFrom::hks_from(hks_cstr(a0)))) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Shape_Named_get_0(a0: i64) -> *const std::os::raw::c_char {
    match hks_ref::<Shape>(a0) { Shape::Named(x) => hks_ret_str((x).clone()), _ => hks_ret_str(String::new()) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Shape_Tree(a0: i64) -> i64 {
    { type T_ = Shape; hks_box(T_::Tree(HksFrom::hks_from(hks_ref::<Option<Node>>(a0).clone()))) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Shape_Tree_get_0(a0: i64) -> i64 {
    match hks_ref::<Shape>(a0) { Shape::Tree(x) => hks_box(HksOwn::<Option<Node>>::hks_own(&*x)), _ => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Node_free(a0: i64) {
    hks_free::<Option<Node>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Node_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Option<Node>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Node_none() -> i64 {
    hks_box(None::<Node>)
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Node_some(a0: i64) -> i64 {
    hks_box(Some(hks_ref::<Node>(a0).clone()))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Node_is_some(a0: i64) -> bool {
    hks_ref::<Option<Node>>(a0).is_some()
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Option_Node_get(a0: i64) -> i64 {
    match hks_ref::<Option<Node>>(a0).as_mut() { Some(x) => hks_ptr(x), None => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_free(a0: i64) {
    hks_free::<Node>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Node>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_get_label(a0: i64) -> *const std::os::raw::c_char {
    hks_ret_str((&mut hks_ref::<Node>(a0).label).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_set_label(a0: i64, a1: *const std::os::raw::c_char) {
    hks_ref::<Node>(a0).label = HksFrom::hks_from(hks_cstr(a1));
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_get_kids(a0: i64) -> i64 {
    hks_ptr(HksBorrow::<Vec<Node>>::hks_borrow(&mut hks_ref::<Node>(a0).kids))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_set_kids(a0: i64, a1: i64) {
    hks_ref::<Node>(a0).kids = HksFrom::hks_from(hks_ref::<Vec<Node>>(a1).clone());
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_get_next(a0: i64) -> i64 {
    hks_box(HksOwn::<Option<Node>>::hks_own(&hks_ref::<Node>(a0).next))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_set_next(a0: i64, a1: i64) {
    hks_ref::<Node>(a0).next = HksFrom::hks_from(hks_ref::<Option<Node>>(a1).clone());
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_get_tags(a0: i64) -> i64 {
    hks_ptr(HksBorrow::<Vec<String>>::hks_borrow(&mut hks_ref::<Node>(a0).tags))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_set_tags(a0: i64, a1: i64) {
    hks_ref::<Node>(a0).tags = HksFrom::hks_from(hks_ref::<Vec<String>>(a1).clone());
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_get_pt(a0: i64) -> i64 {
    hks_ptr(HksBorrow::<Point>::hks_borrow(&mut hks_ref::<Node>(a0).pt))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_set_pt(a0: i64, a1: i64) {
    hks_ref::<Node>(a0).pt = HksFrom::hks_from(hks_ref::<Point>(a1).clone());
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_get_meta(a0: i64) -> i64 {
    hks_ptr(HksBorrow::<std::collections::HashMap<String, i64>>::hks_borrow(&mut hks_ref::<Node>(a0).meta))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_set_meta(a0: i64, a1: i64) {
    hks_ref::<Node>(a0).meta = HksFrom::hks_from(hks_ref::<std::collections::HashMap<String, i64>>(a1).clone());
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_get_seen(a0: i64) -> i64 {
    hks_ptr(HksBorrow::<std::collections::HashSet<String>>::hks_borrow(&mut hks_ref::<Node>(a0).seen))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_set_seen(a0: i64, a1: i64) {
    hks_ref::<Node>(a0).seen = HksFrom::hks_from(hks_ref::<std::collections::HashSet<String>>(a1).clone());
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_get_maybe(a0: i64) -> i64 {
    hks_box(HksOwn::<Option<i64>>::hks_own(&hks_ref::<Node>(a0).maybe))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_set_maybe(a0: i64, a1: i64) {
    hks_ref::<Node>(a0).maybe = HksFrom::hks_from(hks_ref::<Option<i64>>(a1).clone());
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Node_new(a0: *const std::os::raw::c_char, a1: i64, a2: i64, a3: i64, a4: i64, a5: i64, a6: i64, a7: i64) -> i64 {
    { type T_ = Node; hks_box(T_ { label: HksFrom::hks_from(hks_cstr(a0)), kids: HksFrom::hks_from(hks_ref::<Vec<Node>>(a1).clone()), next: HksFrom::hks_from(hks_ref::<Option<Node>>(a2).clone()), tags: HksFrom::hks_from(hks_ref::<Vec<String>>(a3).clone()), pt: HksFrom::hks_from(hks_ref::<Point>(a4).clone()), meta: HksFrom::hks_from(hks_ref::<std::collections::HashMap<String, i64>>(a5).clone()), seen: HksFrom::hks_from(hks_ref::<std::collections::HashSet<String>>(a6).clone()), maybe: HksFrom::hks_from(hks_ref::<Option<i64>>(a7).clone()) }) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Set_Str_free(a0: i64) {
    hks_free::<std::collections::HashSet<String>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Set_Str_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<std::collections::HashSet<String>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Set_Str_new() -> i64 {
    hks_box(<std::collections::HashSet<String>>::new())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Set_Str_len(a0: i64) -> i64 {
    hks_ref::<std::collections::HashSet<String>>(a0).len() as i64
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Set_Str_clear(a0: i64) {
    hks_ref::<std::collections::HashSet<String>>(a0).clear();
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Set_Str_insert(a0: i64, a1: *const std::os::raw::c_char) -> bool {
    hks_ref::<std::collections::HashSet<String>>(a0).insert(hks_cstr(a1))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Set_Str_contains(a0: i64, a1: *const std::os::raw::c_char) -> bool {
    hks_ref::<std::collections::HashSet<String>>(a0).contains(&hks_cstr(a1))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Set_Str_remove(a0: i64, a1: *const std::os::raw::c_char) -> bool {
    hks_ref::<std::collections::HashSet<String>>(a0).remove(&hks_cstr(a1))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Set_Str_items(a0: i64) -> i64 {
    hks_box(hks_ref::<std::collections::HashSet<String>>(a0).iter().cloned().collect::<Vec<String>>())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_Int_free(a0: i64) {
    hks_free::<std::collections::HashMap<String, i64>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_Int_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<std::collections::HashMap<String, i64>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_Int_new() -> i64 {
    hks_box(<std::collections::HashMap<String, i64>>::new())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_Int_len(a0: i64) -> i64 {
    hks_ref::<std::collections::HashMap<String, i64>>(a0).len() as i64
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_Int_clear(a0: i64) {
    hks_ref::<std::collections::HashMap<String, i64>>(a0).clear();
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_Int_insert(a0: i64, a1: *const std::os::raw::c_char, a2: i64) {
    hks_ref::<std::collections::HashMap<String, i64>>(a0).insert(hks_cstr(a1), a2);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_Int_contains(a0: i64, a1: *const std::os::raw::c_char) -> bool {
    hks_ref::<std::collections::HashMap<String, i64>>(a0).contains_key(&hks_cstr(a1))
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_Int_remove(a0: i64, a1: *const std::os::raw::c_char) -> bool {
    hks_ref::<std::collections::HashMap<String, i64>>(a0).remove(&hks_cstr(a1)).is_some()
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_Int_get(a0: i64, a1: *const std::os::raw::c_char) -> i64 {
    match hks_ref::<std::collections::HashMap<String, i64>>(a0).get_mut(&hks_cstr(a1)) { Some(x) => (*x).clone(), None => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_Int_keys(a0: i64) -> i64 {
    hks_box(hks_ref::<std::collections::HashMap<String, i64>>(a0).keys().cloned().collect::<Vec<String>>())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Dict_Str_Int_values(a0: i64) -> i64 {
    hks_box(hks_ref::<std::collections::HashMap<String, i64>>(a0).values().cloned().collect::<Vec<i64>>())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Node_free(a0: i64) {
    hks_free::<Vec<Node>>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Node_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Vec<Node>>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Node_new() -> i64 {
    hks_box(Vec::<Node>::new())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Node_len(a0: i64) -> i64 {
    hks_ref::<Vec<Node>>(a0).len() as i64
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Node_clear(a0: i64) {
    hks_ref::<Vec<Node>>(a0).clear();
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Node_push(a0: i64, a1: i64) {
    hks_ref::<Vec<Node>>(a0).push(hks_ref::<Node>(a1).clone());
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Node_get(a0: i64, a1: i64) -> i64 {
    match hks_ref::<Vec<Node>>(a0).get_mut(a1 as usize) { Some(x) => hks_ptr(x), None => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Node_set(a0: i64, a1: i64, a2: i64) {
    if let Some(x) = hks_ref::<Vec<Node>>(a0).get_mut(a1 as usize) { *x = hks_ref::<Node>(a2).clone(); }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Node_insert(a0: i64, a1: i64, a2: i64) {
    let v = hks_ref::<Vec<Node>>(a0); let i = (a1 as usize).min(v.len()); v.insert(i, hks_ref::<Node>(a2).clone());
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Node_pop(a0: i64) -> i64 {
    match hks_ref::<Vec<Node>>(a0).pop() { Some(x) => hks_box(x), None => 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_List_Node_remove(a0: i64, a1: i64) -> i64 {
    let v = hks_ref::<Vec<Node>>(a0); if (a1 as usize) < v.len() { let x = v.remove(a1 as usize); hks_box(x) } else { 0 }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Point_free(a0: i64) {
    hks_free::<Point>(a0);
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Point_clone(a0: i64) -> i64 {
    hks_box(hks_ref::<Point>(a0).clone())
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Point_get_x(a0: i64) -> i64 {
    (*&mut hks_ref::<Point>(a0).x).clone()
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Point_set_x(a0: i64, a1: i64) {
    hks_ref::<Point>(a0).x = a1;
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Point_get_y(a0: i64) -> i64 {
    (*&mut hks_ref::<Point>(a0).y).clone()
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Point_set_y(a0: i64, a1: i64) {
    hks_ref::<Point>(a0).y = a1;
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Point_new(a0: i64, a1: i64) -> i64 {
    { type T_ = Point; hks_box(T_ { x: a0, y: a1 }) }
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Point_new_origin() -> i64 {
    let r = Point::new_origin();
    hks_box(r)
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Point_norm(a0: i64) -> i64 {
    let r = hks_ref::<Point>(a0).norm();
    r
}
#[no_mangle]
pub unsafe extern "C" fn hksffi_t_Point_add(a0: i64, a1: i64) -> i64 {
    let r = hks_ref::<Point>(a0).add(hks_ref::<Point>(a1));
    hks_box(r)
}
